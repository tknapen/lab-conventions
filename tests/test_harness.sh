#!/usr/bin/env bash
# Regression checks for the harness itself: deploy.sh, the two hook scripts and
# their registration in settings.json. Builds throwaway repositories from the
# current working tree and touches nothing else.   Run:  bash tests/test_harness.sh
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always \
       GIT_CONFIG_KEY_1=init.defaultBranch GIT_CONFIG_VALUE_1=main \
       GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
fails=0
ok()    { printf 'ok    %s\n' "$1"; }
bad()   { printf 'FAIL  %s\n' "$1"; fails=$((fails + 1)); }
must()  { local label="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$label"; else bad "$label"; fi; }
has()   { if printf '%s' "$2" | grep -qE -- "$3"; then ok "$1"; else bad "$1 (got: ${2:0:200})"; fi; }
lacks() { if printf '%s' "$2" | grep -qE -- "$3"; then bad "$1 (got: ${2:0:200})"; else ok "$1"; fi; }
die()   { echo "setup failed: $1"; exit 2; }

# --- a project that vendors a snapshot of this working tree as its submodule ---
cp -R "$REPO/." "$T/conv" && rm -rf "$T/conv/.git" || die "snapshot"
(cd "$T/conv" && git init -q && git add -A && git commit -qm snapshot) || die "snapshot commit"
git init -q --bare "$T/origin.git"; mkdir "$T/store"
git init -q "$T/p" && cd "$T/p" && git remote add origin "$T/origin.git" || die "project"
git submodule add -q "$T/conv" lab-conventions 2>/dev/null || die "submodule"
STATUS="$T/p/lab-conventions/templates/hooks/branch_status.py"
st()    { CLAUDE_PROJECT_DIR="${DIR:-$T/p}" python3 "$STATUS" "$@"; }
reg()   { python3 -c 'import json,sys; hooks=json.load(open(".claude/settings.json")).get("hooks",{})
print("\n".join(h["command"] for ms in hooks.values() for m in ms for h in m.get("hooks",[]) if sys.argv[1] in h.get("command","")))' "$1"; }
commit() { git add -A && git commit -qm "$1"; }
task()  { git switch -q --no-track -c "$1" origin/main && { [ -z "${2:-}" ] || git commit -q --allow-empty -m "charter: $2"; }; }
lines() { python3 -c 'import sys; print("\n".join("x = %d" % i for i in range(int(sys.argv[1]))))' "$1"; }

# --- deploy: fresh, idempotent, and a re-deploy over old registrations ---
must "fresh deploy passes its doctor" ./lab-conventions/deploy.sh
before="$(cksum < .claude/settings.json)"; ./lab-conventions/deploy.sh >/dev/null 2>&1
must "second deploy leaves settings.json unchanged" [ "$before" = "$(cksum < .claude/settings.json)" ]
must "deploy wires the independent auditor" grep -q "^name: branch-auditor" .claude/agents/branch-auditor.md
template_status="$(reg branch_status)"; template_protect="$(reg block_protected_writes)"
cat > .claude/settings.json <<'EOF'
{"permissions": {"allow": ["Bash(my-tool:*)"]},
 "hooks": {"PreToolUse": [{"matcher": "Write|Edit|MultiEdit|NotebookEdit|Bash", "hooks": [{"type": "command", "command": "python3 lab-conventions/templates/hooks/block_protected_writes.py"}]}],
           "SessionStart": [{"hooks": [{"type": "command", "command": "python3 \"$CLAUDE_PROJECT_DIR/lab-conventions/templates/hooks/branch_status.py\""}]}],
           "Stop": [{"hooks": [{"type": "command", "command": "echo mine"}]}]}}
EOF
must "re-deploy over old registrations passes" ./lab-conventions/deploy.sh
must "old write-protection registration replaced, not duplicated" [ "$(reg block_protected_writes)" = "$template_protect" ]
must "old status registration replaced, not duplicated" [ "$(reg branch_status)" = "$template_status" ]
has  "the user's own hook is kept" "$(reg 'echo mine')" "echo mine"
must "the user's own permission is kept" grep -q "my-tool" .claude/settings.json
printf '%s' '{"hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": "python3 \"$CLAUDE_PROJECT_DIR/lab-conventions/templates/hooks/block_protected_writes.py\""}]}]}}' > "$T/old.json"
cp .claude/settings.json "$T/new.json" && cp "$T/old.json" .claude/settings.json
has  "doctor warns about an unguarded registration" "$(./lab-conventions/deploy.sh --check 2>&1)" "WARN .*block_protected_writes hook fails when lab-conventions/ is empty"
cp "$T/new.json" .claude/settings.json

# --- an empty conventions directory must not lock the session ---
mkdir -p "$T/empty/lab-conventions"
echo '{}' | CLAUDE_PROJECT_DIR="$T/empty" bash -c 'python3 "$CLAUDE_PROJECT_DIR/lab-conventions/templates/hooks/block_protected_writes.py"' >/dev/null 2>&1
must "negative control: an unguarded command exits 2 (a blocking deny)" [ $? -eq 2 ]
must "guarded write-protection hook lets the call through" bash -c "echo '{}' | CLAUDE_PROJECT_DIR='$T/empty' bash -c \"\$1\"" _ "$template_protect"
has  "session-start hook announces it" "$(CLAUDE_PROJECT_DIR="$T/empty" bash -c "$template_status")" "NOT LOADED"

# --- a bare git worktree heals with the one command the notice names ---
rmdir data/raw && ln -s "$T/store" data/raw && echo "data/raw" >> .gitignore
commit skeleton && git push -q -u origin main 2>/dev/null && git remote set-head origin main >/dev/null || die "push"
git worktree add -q --no-track -b t/wt "$T/p-wt" origin/main || die "worktree"
has  "new worktree says NOT LOADED" "$(CLAUDE_PROJECT_DIR="$T/p-wt" bash -c "$template_status")" "NOT LOADED"
must "submodule update + deploy heals it" bash -c "cd '$T/p-wt' && git submodule update --init -q && ./lab-conventions/deploy.sh"
must "worktree data/raw links to the same storage" [ "$(cd "$T/p-wt/data/raw" 2>/dev/null && pwd -P)" = "$(cd "$T/store" && pwd -P)" ]
has  "healed worktree reports its branch" "$(DIR="$T/p-wt" st)" "Branch t/wt"

# --- the status line ---
has  "on the trunk" "$(st)" "On main, the trunk"
task a/ok "small thing" && lines 10 > a.py && commit work
has  "healthy branch: charter and verdict" "$(st)" 'charter "small thing".*within budget.*fits this charter'
git switch -q --no-track -c a/log origin/main && git commit -q --allow-empty -m "charter: logged thing" -m "Log: docs/notes/x.log.md" && lines 5 > l.py && commit work
has  "a charter's log with no entry is flagged" "$(st)" 'log: docs/notes/x.log.md.*no committed entry'
mkdir -p docs/notes && echo "## entry" > docs/notes/x.log.md && commit "log entry"
out="$(st)"; has "with an entry, the next duty is named" "$out" "branch-auditor"; lacks "and the flag is gone" "$out" "no committed entry"
git switch -q --no-track -c a/empty origin/main && lines 3 > e.py && git add -A && git commit -q --allow-empty-message -m "" && git commit -q --allow-empty -m "charter: empty first message" -m "Log: none"
out="$(st)"; has "a commit with an empty message is handled" "$out" 'charter "empty first message"'; lacks "and 'Log: none' names no log" "$out" "log:"
task a/nocharter && lines 10 > b.py && commit work
out="$(st)"; has "no charter: asks for one" "$out" "no charter.*Add its charter"; lacks "no charter is not an alarm" "$out" "OVER BUDGET"
task a/big "big thing" && lines 600 > big.py && commit work
has  "over the size budget" "$(st)" "OVER BUDGET on size"
echo "max_lines = 10000" > .lab-branch-budget; has "config raises the limit" "$(st)" "within budget \(7 days, 10000 lines\)"
echo "exempt = a/b*" > .lab-branch-budget;     has "config exempts a branch" "$(st)" "exempt from the budgets"
echo "max_dayz = 3" > .lab-branch-budget;      has "a bad config line is reported" "$(st)" "cannot use the line 'max_dayz = 3'"
rm .lab-branch-budget
task a/data "data only" && lines 3000 > table.tsv && lines 3000 > meta.json && commit data
has  "data files are not counted" "$(st)" "; 0 changed lines;.*within budget"
task a/old "old thing" && lines 10 > old.py && git add -A \
  && GIT_COMMITTER_DATE="$(($(date +%s) - 30 * 86400)) +0000" git commit -qm work
has  "over the age budget" "$(st)" "30 days old.*OVER BUDGET on age"
task a/squash "squashed thing" && lines 50 > sq.py && commit work
git switch -q main && git merge -q --squash a/squash >/dev/null 2>&1 && commit "squashed" && git push -q origin main 2>/dev/null && git switch -q a/squash
out="$(st)"; has "squash-merged branch is recognised" "$out" "already merged"; lacks "and is not an alarm" "$out" "OVER BUDGET"
task a/base "base work" && lines 5 > base.py && commit work
git switch -q -c a/top && git commit -q --allow-empty -m "charter: top work" && lines 5 > top.py && commit work
has  "stacked branch shows its own charter" "$(st)" 'charter "top work"'
task a/accent "café résumé" && lines 5 > c.py && commit work
has  "ASCII-only terminal still gets the line" "$(PYTHONIOENCODING=ascii LC_ALL=C st)" "lab branch status.*caf.*within budget"
git branch -q synced/main main
out="$(st --all)"; has "--all lists task branches" "$out" "a/big +charter"; lacks "--all skips git-annex branches" "$out" "synced/main"
out="$(st --check)"; code=$?
must "--check exits 1 when a branch is over budget" [ "$code" -eq 1 ]
has  "doctor warns about over-budget branches" "$(./lab-conventions/deploy.sh --check 2>&1)" "WARN .*over the scope budget: .*a/big"
has  "--check names them" "$out" "a/big"; has "--check names the old one" "$out" "a/old"; lacks "--check omits healthy and merged ones" "$out" "a/ok|a/squash|a/data"
must "outside a git repository: silent, exit 0" bash -c "[ -z \"\$(CLAUDE_PROJECT_DIR='$T/store' python3 '$STATUS')\" ]"
git push -q origin a/ok 2>/dev/null && git clone -q --depth 1 --branch a/ok "file://$T/origin.git" "$T/shallow" 2>/dev/null
has  "shallow single-branch clone: says so instead of guessing" "$(DIR="$T/shallow" st)" "scope not computed"

# --- optional: Python 3.9 (stock macOS), another vendoring name, the just recipe ---
py39="$(command -v python3.9 || ls "$HOME"/.local/share/uv/python/cpython-3.9*/bin/python3.9 2>/dev/null | head -1)"
if [ -n "$py39" ]; then
  has "status script runs on Python 3.9" "$(CLAUDE_PROJECT_DIR="$T/p" "$py39" "$STATUS")" "lab branch status"
else echo "skip  Python 3.9 not installed"; fi
git init -q "$T/q" && cd "$T/q" && git submodule add -q "$T/conv" conv 2>/dev/null && ./conv/deploy.sh >/dev/null 2>&1
has  "another vendoring name is written into the registrations" "$(reg branch_status)" 'CLAUDE_PROJECT_DIR/conv"'
cd "$T/p" && git switch -q main
if ${JUST:-just} --version >/dev/null 2>&1; then
  ${JUST:-just} branch t/recipe "recipe scope" >/dev/null 2>&1
  has "just branch writes a one-line charter" "$(git log -1 --format=%B)" "^charter: recipe scope$"; lacks "with no empty Out line" "$(git log -1 --format=%B)" "Out:"
  git switch -q main && ${JUST:-just} branch t/recipe2 "s" "" "" "docs/notes/y.log.md" >/dev/null 2>&1
  has "just branch records the decision log" "$(git log -1 --format=%B)" "^Log: docs/notes/y.log.md$"
else echo "skip  just not installed (set JUST=... to test the recipe)"; fi

echo; if [ "$fails" -eq 0 ]; then echo "all harness checks passed"; else echo "$fails harness check(s) FAILED"; exit 1; fi
