#!/usr/bin/env bash
# deploy.sh — deploy the lab conventions as a project's harness. Idempotent.
#
# Usage (from the project root, after vendoring lab-conventions/ as a submodule):
#   ./lab-conventions/deploy.sh            # scaffold + wire + doctor
#   ./lab-conventions/deploy.sh --check    # doctor only, change nothing
#   ./lab-conventions/deploy.sh --copy     # copy instead of symlink (e.g. Windows)
set -euo pipefail

MODE="deploy"; LINK="symlink"
for arg in "$@"; do
  case "$arg" in
    --check) MODE="check" ;;
    --copy)  LINK="copy" ;;
    *) echo "unknown flag: $arg (use --check / --copy)"; exit 2 ;;
  esac
done

# Locate: this script lives at <project>/lab-conventions/deploy.sh
CONV_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ_DIR="$(dirname "$CONV_DIR")"
CONV_NAME="$(basename "$CONV_DIR")"
cd "$PROJ_DIR"

SKILLS=(checking-robustness reporting-results interpretation-dashboards logging-decisions persisting-data scientific-figures scoping-branches bootstrapping-project)
AGENTS=(branch-auditor)
PASS=(); FAIL=(); SKIPPED=(); DONE=()

note()  { DONE+=("$1"); }
skip()  { SKIPPED+=("$1"); }

link_or_copy() { # $1 target(rel to link location) $2 linkpath
  if [ "$LINK" = "symlink" ]; then ln -s "$1" "$2"; else cp -r "$(dirname "$2")/$1" "$2"; fi
}

if [ "$MODE" = "deploy" ]; then
  # 1) Scaffold the canonical tree (only what's missing). In a linked git
  # worktree an untracked data/raw symlink is not checked out, and an empty
  # directory in its place would silently hide the data: link to the same target.
  main_wt="$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p' || true)"
  if [ -n "$main_wt" ] && [ -L "$main_wt/data/raw" ] && [ ! -e data/raw ] && [ ! -L data/raw ] \
     && [ "$(cd "$main_wt" && pwd -P)" != "$(pwd -P)" ] && raw_target="$(cd "$main_wt/data/raw" 2>/dev/null && pwd -P)"; then
    mkdir -p data && ln -s "$raw_target" data/raw; note "linked data/raw to the main worktree's target"
  fi
  for d in src tests notebooks workflow scripts data/raw data/processed data/generated results/figures results/tables logs docs/notes .claude/skills .claude/rules .claude/hooks .claude/agents; do
    if [ -d "$d" ]; then skip "dir $d"; else mkdir -p "$d"; note "created $d/"; fi
  done

  # 2) Templates for missing files only — never overwrite
  # "dst:template" pairs — no associative array, macOS ships bash 3.2
  for pair in justfile:justfile pyproject.toml:pyproject.toml .gitignore:gitignore \
              .pre-commit-config.yaml:pre-commit-config.yaml CLAUDE.md:CLAUDE.md \
              notebooks/TEMPLATE_results.py:results_notebook.py; do
    dst="${pair%%:*}"; tpl="${pair#*:}"
    if [ -e "$dst" ]; then skip "file $dst"; else cp "$CONV_DIR/templates/$tpl" "$dst"; note "created $dst"; fi
  done

  # 3) Wire skills and rules (relative symlinks survive clones on the same OS)
  for s in "${SKILLS[@]}"; do
    dst=".claude/skills/$s"
    if [ -e "$dst" ] || [ -L "$dst" ]; then skip "skill $s"
    else link_or_copy "../../$CONV_NAME/skills/$s" "$dst"; note "wired skill $s"; fi
  done
  if [ -e ".claude/rules/lab" ] || [ -L ".claude/rules/lab" ]; then skip "rules dir"
  else link_or_copy "../../$CONV_NAME/rules" ".claude/rules/lab"; note "wired rules"; fi
  for a in "${AGENTS[@]}"; do
    dst=".claude/agents/$a.md"
    if [ -e "$dst" ] || [ -L "$dst" ]; then skip "agent $a"
    else link_or_copy "../../$CONV_NAME/agents/$a.md" "$dst"; note "wired agent $a"; fi
  done

  # 4) Settings: created from the template, or merged into an existing file
  # (never removes user entries). The merge only adds permissions. Lab hooks are matched by SCRIPT NAME, not by whole-entry
  # equality, and their command is set to the template's: a changed template
  # then replaces the old registration instead of landing beside it. (An old
  # unguarded command makes python3 exit 2 - a blocking deny on every matched
  # tool call - whenever the submodule is empty or the shell has left the
  # project root.) Hooks that are not the lab's are never touched.
  merge_result=$(python3 - "$CONV_DIR/templates/settings.json" ".claude/settings.json" "$CONV_NAME" <<'PYEOF'
import json, os, sys
tpl_path, cur_path, conv_name = sys.argv[1:4]
tpl = json.loads(open(tpl_path).read().replace("lab-conventions", conv_name))
if not os.path.exists(cur_path):
    json.dump(tpl, open(cur_path, "w"), indent=2); print("created"); raise SystemExit
cur, changed = json.load(open(cur_path)), False
perms = cur.setdefault("permissions", {})
for key in ("allow", "deny"):
    have = perms.setdefault(key, [])
    for entry in tpl.get("permissions", {}).get(key, []):
        if entry not in have:
            have.append(entry); changed = True
hooks = cur.setdefault("hooks", {})
registered = [h for matchers in hooks.values() for m in matchers for h in m.get("hooks", [])]
for event, matchers in tpl.get("hooks", {}).items():
    for m in matchers:
        cmd = m["hooks"][0].get("command", "")
        script = next((s for s in ("block_protected_writes.py", "branch_status.py") if s in cmd), None)
        mine = [h for h in registered if script and script in h.get("command", "")]
        for h in mine:
            if h["command"] != cmd:
                h["command"] = cmd; changed = True
        if not mine and m not in hooks.setdefault(event, []):
            hooks[event].append(m); changed = True
if changed:
    json.dump(cur, open(cur_path, "w"), indent=2)
print("merged" if changed else "unchanged")
PYEOF
  )
  case "$merge_result" in
    created) note "created .claude/settings.json" ;;
    merged)  note "settings merged (permissions added, lab hooks updated)" ;;
    *)       skip "settings (up to date)" ;;
  esac
fi

# 5) Doctor — always runs
WARN=(); MIGRATION=0
check() { # $1 label $2 command
  if eval "$2" >/dev/null 2>&1; then PASS+=("$1"); else FAIL+=("$1"); fi
}
check "conventions vendored"        "[ -f '$CONV_DIR/CORE.md' ]"

# CLAUDE.md must import the always-on core (v2 projects point at the old numbered files instead)
if grep -q "@$CONV_NAME/CORE.md" CLAUDE.md 2>/dev/null; then
  PASS+=("CLAUDE.md imports CORE.md")
else
  FAIL+=("CLAUDE.md does not import CORE.md — replace the old 'Lab conventions' follow-block with the single line '@$CONV_NAME/CORE.md' (keep all project-specific content), or run /bootstrapping-project in a Claude session to have the splice done for you")
  MIGRATION=1
fi
stale=$(grep -oE "$CONV_NAME/[0-9]{2}-[a-z-]+\.md" CLAUDE.md 2>/dev/null | sort -u | tr '\n' ' ' || true)
if [ -n "$stale" ]; then
  WARN+=("CLAUDE.md references the pre-v3 numbered layout: ${stale}— these files no longer exist; old→new map in $CONV_NAME/LAB_CONVENTIONS.md")
  MIGRATION=1
fi
if grep -qE '"Write\(\./(data/raw|uv\.lock|pixi\.lock)' .claude/settings.json 2>/dev/null; then
  WARN+=("settings.json carries superseded Write() deny entries from the v2 template — remove them; Edit() rules cover all file-editing tools")
  MIGRATION=1
fi

check "canonical tree present"      "[ -d src ] && [ -d data/raw ] && [ -d notebooks ]"
for s in "${SKILLS[@]}"; do
  check "skill $s resolves"         "[ -f '.claude/skills/$s/SKILL.md' ]"
done
check "rules resolve"               "[ -f .claude/rules/lab/notebooks.md ]"
for a in "${AGENTS[@]}"; do
  check "agent $a resolves"         "[ -f '.claude/agents/$a.md' ]"
done
check "settings deny data/raw"      "grep -q 'data/raw' .claude/settings.json"
check "settings hook wired"         "grep -q 'block_protected_writes' .claude/settings.json"
check "hook script runs"            "echo '{}' | python3 '$CONV_DIR/templates/hooks/block_protected_writes.py'"

# The hook must be registered by an ANCHORED path: a relative path write-locks
# every matched tool call whenever a session's shell leaves the project root
# (the interpreter exits 2 before the script's fail-open guard can run).
# Execute the REGISTERED command string from a subdirectory, as Claude Code
# would — the check above only proves the script itself is healthy.
registered_cmd() { # $1 hook script name -> the command string registered for it, if any
  python3 - "$1" <<'PYEOF' 2>/dev/null || true
import json, sys
try:
    cfg = json.load(open(".claude/settings.json"))
except Exception:
    raise SystemExit
for ms in cfg.get("hooks", {}).values():
    for m in ms:
        for h in m.get("hooks", []):
            if h.get("type") == "command" and sys.argv[1] in h.get("command", ""):
                print(h["command"]); raise SystemExit
PYEOF
}
reg_cmd=$(registered_cmd block_protected_writes)
if [ -n "$reg_cmd" ]; then
  if (cd "$CONV_DIR" && echo '{}' | CLAUDE_PROJECT_DIR="$PROJ_DIR" bash -c "$reg_cmd") >/dev/null 2>&1; then
    PASS+=("registered hook command runs from a subdirectory")
  else
    FAIL+=("registered hook command fails when cwd is not the project root — a cwd-fragile registration blocks ALL matched tool calls; anchor it: python3 \"\$CLAUDE_PROJECT_DIR/$CONV_NAME/templates/hooks/block_protected_writes.py\"")
  fi
fi

# Both registered lab hooks must survive an EMPTY conventions directory (a clone
# without --recurse-submodules, a new git worktree): an unguarded command exits 2
# there, which blocks every matched tool call, including the one that would fix it.
empty_dir="$(mktemp -d)"
for script in block_protected_writes branch_status; do
  cmd=$(registered_cmd "$script")
  if [ -n "$cmd" ] && ! (echo '{}' | CLAUDE_PROJECT_DIR="$empty_dir" bash -c "$cmd") >/dev/null 2>&1; then
    WARN+=("the registered $script hook fails when $CONV_NAME/ is empty, which can block every tool call in a fresh clone or worktree - re-run ./$CONV_NAME/deploy.sh (it updates the registration)")
  fi
done
rmdir "$empty_dir" 2>/dev/null || true

# Branch scope (scoping-branches skill). Visibility only: never a FAIL.
status_cmd=$(registered_cmd branch_status)
if [ -z "$status_cmd" ]; then
  WARN+=("session-start branch status hook not wired - re-run ./$CONV_NAME/deploy.sh (the settings merge adds it)")
elif (cd "$CONV_DIR" && CLAUDE_PROJECT_DIR="$PROJ_DIR" bash -c "$status_cmd") >/dev/null 2>&1; then
  PASS+=("branch status hook wired and runs from a subdirectory")
else
  WARN+=("the registered branch status hook fails when run from a subdirectory - re-run ./$CONV_NAME/deploy.sh")
fi
over=$( { python3 "$CONV_DIR/templates/hooks/branch_status.py" --check 2>/dev/null || true; } | tr '\n' ' ')
if [ -n "$over" ]; then
  WARN+=("branches over the scope budget: ${over}- see: python3 $CONV_NAME/templates/hooks/branch_status.py --all; the scoping-branches skill has the options and the rescue recipe")
fi

check "justfile present"            "[ -f justfile ]"
if git -C "$CONV_DIR" describe --tags --exact-match >/dev/null 2>&1; then
  PASS+=("submodule pinned to a tag")
else
  WARN+=("submodule not pinned to a tag (pin with: cd $CONV_NAME && git checkout <tag>)")
fi

# Report
if [ "$MODE" = "deploy" ]; then
  [ ${#DONE[@]} -gt 0 ]    && printf 'did:     %s\n' "${DONE[@]}"
  [ ${#SKIPPED[@]} -gt 0 ] && echo "skipped: ${#SKIPPED[@]} already-present items"
fi
[ ${#PASS[@]} -gt 0 ] && printf 'PASS  %s\n' "${PASS[@]}"
[ ${#WARN[@]} -gt 0 ] && printf 'WARN  %s\n' "${WARN[@]}"
[ "$MIGRATION" = 1 ] && echo "note: migration findings above — after fixing, also review this project's auto memory (/memory in a Claude session) for stale numbered-file references."
if [ ${#FAIL[@]} -gt 0 ]; then
  printf 'FAIL  %s\n' "${FAIL[@]}"
  echo "→ fix the FAILs above, then re-run ./$CONV_NAME/deploy.sh --check"
  exit 1
fi
echo "All checks passed. In a Claude session, run /context to confirm CORE.md is loaded."
