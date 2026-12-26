#!/usr/bin/env python3
"""Branch scope status: the SessionStart hook and the `just branch-status` CLI.

Reports a branch against the lab's two scope budgets (scoping-branches skill):
age since its first own commit, and changed lines of code and prose against
the trunk. Data-like and generated files are not counted (NOT_COUNTED below).

  (no flag)  one line for the current branch (the SessionStart hook)
  --all      one line for every local branch
  --check    over-budget branch names, one per line; exit 1 if there are any

Budgets: the defaults below, changed per project in `.lab-branch-budget` at the
repository root (`max_days = 14`, `max_lines = 800`, `exclude = docs/api/`,
`exempt = paper/*`; `exclude` and `exempt` add to the lists).

Reads local refs only (never fetches), so "behind" is as of the last fetch.
As a hook it always exits 0 and, inside a git repository, always prints one
line, also when it cannot compute. Python 3.9 compatible (stock macOS).
"""

import fnmatch
import os
import re
import subprocess
import sys
import time

DEFAULTS = {"max_days": 7, "max_lines": 500}
NOT_COUNTED = ["*.lock", "*.ipynb", "*.csv", "*.tsv", "*.json", "*.svg", "data/", "results/"]
MANAGED = ["git-annex", "synced/*", "adjusted/*"]  # git-annex / DataLad bookkeeping, not task branches
CONFIG = ".lab-branch-budget"
TAG = "[lab branch status]"
CHARTER = "git commit --allow-empty -m 'charter: <scope>'"


def git(root, *args):
    done = subprocess.run(["git", "-C", root] + list(args), stdout=subprocess.PIPE,
                          stderr=subprocess.DEVNULL, universal_newlines=True, timeout=15)
    if done.returncode:
        raise RuntimeError(" ".join(args))
    return done.stdout.strip()


def load_budgets(root):
    budgets = dict(DEFAULTS, exempt=[], exclude=list(NOT_COUNTED), problems=[])
    try:
        lines = open(os.path.join(root, CONFIG)).read().splitlines()
    except OSError:
        lines = []
    for raw in lines:
        key, sep, value = (part.strip() for part in raw.split("#", 1)[0].partition("="))
        if key in DEFAULTS and value.isdigit():
            budgets[key] = int(value)
        elif key in ("exempt", "exclude") and sep:
            budgets[key] += [item.strip() for item in value.split(",") if item.strip()]
        elif key or sep:
            budgets["problems"].append("%s: cannot use the line '%s'" % (CONFIG, raw.strip()))
    return budgets


def trunk_ref(root):
    try:
        return git(root, "symbolic-ref", "--quiet", "--short", "refs/remotes/origin/HEAD")
    except RuntimeError:
        have = git(root, "for-each-ref", "--format=%(refname:short)", "refs/heads", "refs/remotes/origin").splitlines()
        return next((ref for ref in ("origin/main", "origin/master", "main", "master") if ref in have), None)


def already_merged(root, trunk, branch):
    """True when merging the branch into the trunk would change nothing (covers squash merges)."""
    try:
        merged = git(root, "merge-tree", "--write-tree", trunk, branch).splitlines()[0]
        return merged == git(root, "rev-parse", trunk + "^{tree}")
    except (RuntimeError, IndexError):
        return False  # conflicting later edits, or git older than 2.38: reported as unmerged


def measure(root, trunk, branch, budgets):
    try:
        git(root, "merge-base", trunk, branch)
    except RuntimeError:
        return None  # no common history in this checkout (a shallow clone, an unrelated branch)
    span = trunk + "..." + branch
    behind, ahead = (int(n) for n in git(root, "rev-list", "--left-right", "--count", span).split())
    row = {"branch": branch, "ahead": ahead, "behind": behind, "days": 0, "lines": 0, "charter": "", "log": "",
           "merged": False, "over": [], "exempt": any(fnmatch.fnmatch(branch, p) for p in budgets["exempt"])}
    if not ahead:
        return row
    own = [(line + "  ").split(" ", 2)  # padded: a commit with an empty subject still gives three fields
           for line in git(root, "log", "--format=%ct %H %s", trunk + ".." + branch).splitlines()]
    row["days"] = int((time.time() - min(int(stamp) for stamp, _, _ in own)) // 86400)
    charter = next((entry for entry in own if entry[2].lower().startswith("charter:")), None)  # the most recent one
    if charter:
        row["charter"] = charter[2][8:].strip()
        named = re.search(r"(?mi)^log:\s*(\S+)", git(root, "show", "-s", "--format=%b", charter[1]))
        if named and named.group(1).lower() != "none":  # the log an analysis branch names; its entry is the plan
            row["log"] = named.group(1)
            row["log_entry"] = bool(git(root, "diff", "--name-only", span, "--", named.group(1)))
    stat = git(root, "diff", "--shortstat", span, "--", ".", *[":(exclude)" + p for p in budgets["exclude"]])
    row["lines"] = sum(int(n) for n in re.findall(r"(\d+) (?:insertion|deletion)", stat))
    row["merged"] = bool(git(root, "diff", "--name-only", span)) and already_merged(root, trunk, branch)
    if not (row["exempt"] or row["merged"]):
        row["over"] = [name for name, value, limit in (("age", row["days"], budgets["max_days"]),
                                                      ("size", row["lines"], budgets["max_lines"])) if value > limit]
    return row


def describe(row, trunk, budgets):
    if not row["ahead"]:
        return "no commits of its own (new, or already merged); %d behind %s" % (row["behind"], trunk)
    charter = 'charter "%s"' % row["charter"] if row["charter"] else "no charter"
    charter += " (log: %s)" % row["log"] if row["log"] else ""
    facts = "%s; %d days old; %d changed lines; %d ahead / %d behind %s" % (
        charter, row["days"], row["lines"], row["ahead"], row["behind"], trunk)
    limits = "%d days, %d lines" % (budgets["max_days"], budgets["max_lines"])
    if row["merged"]:
        return "%s; already merged (its changes are all on %s)" % (facts, trunk)
    if row["exempt"]:
        return "%s; exempt from the budgets (declared long-lived in %s)" % (facts, CONFIG)
    if row["over"]:
        return "%s; OVER BUDGET on %s (budget: %s)" % (facts, " and ".join(row["over"]), limits)
    return "%s; within budget (%s)" % (facts, limits)


def managed(branch):
    return any(fnmatch.fnmatch(branch, pattern) for pattern in MANAGED)


def hook_text(root):
    trunk = trunk_ref(root)
    current = git(root, "branch", "--show-current")
    if not current:
        return "Detached HEAD: create a task branch before committing (scoping-branches skill)."
    if managed(current):
        return "%s is managed by git-annex/DataLad; branch scope is not tracked on it." % current
    if trunk is None:
        return "No trunk found (origin/HEAD, origin/main, origin/master, main, master); scope not computed."
    name = trunk.split("/", 1)[1] if trunk.startswith("origin/") else trunk
    if current == name:
        return ("On %s, the trunk. Put new work on a task branch with a charter: git switch -c <name>, then %s."
                % (name, CHARTER))
    budgets = load_budgets(root)
    row = measure(root, trunk, current, budgets)
    if row is None:
        return ("Branch %s has no common history with %s in this checkout (a shallow clone? try: git fetch "
                "--unshallow); scope not computed." % (current, trunk))
    text = "Branch %s: %s." % (current, describe(row, trunk, budgets))
    if not row["ahead"]:
        text += " Bring it up to %s if it is behind, then write its charter before the first change: %s." % (name, CHARTER)
    elif row["merged"]:
        text += " Start the next task from fresh %s; this branch can be deleted." % name
    elif row["over"]:
        text += (" Before adding work here, tell the user and offer the options in the scoping-branches skill: merge "
                 "the finished part, split, or a fresh branch (old branches: its references/rescue.md).")
    elif not row["charter"]:
        text += " Add its charter before more work: %s." % CHARTER
    elif row["log"] and not row["log_entry"]:
        text += (" Its charter names the log %s, which has no committed entry from this branch yet: write the "
                 "question and expectation there before the first run." % row["log"])
    else:
        text += (" Check that the requested task fits this charter. Before asking for a merge: just check, the "
                 "branch-auditor, and the branch report (scoping-branches skill).")
    return " ".join([text] + ["(%s)" % problem for problem in budgets["problems"]])


def all_rows(root, trunk, budgets):
    name = trunk.split("/", 1)[1] if trunk.startswith("origin/") else trunk
    rows = []
    for branch in git(root, "for-each-ref", "--format=%(refname:short)", "refs/heads").splitlines():
        if branch == name or managed(branch):
            continue
        rows.append(measure(root, trunk, branch, budgets) or {"branch": branch, "over": [], "nobase": True})
    return rows


def main(argv):
    mode = argv[1] if len(argv) > 1 else "--hook"
    hook = mode not in ("--all", "--check")
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")  # a non-UTF-8 terminal must not silence the report
    try:
        root = git((os.environ.get("CLAUDE_PROJECT_DIR") if hook else None) or os.getcwd(), "rev-parse", "--show-toplevel")
    except Exception:
        return 0  # not a git repository (or no git): nothing to report
    if hook:
        try:
            text = hook_text(root)
        except Exception as error:  # a status report must never block or silently vanish
            text = "unavailable (%s); run this script with --all in the project to see why." % type(error).__name__
        print(TAG, text)
        return 0
    trunk, budgets = trunk_ref(root), load_budgets(root)
    if trunk is None:
        print("No trunk found (origin/HEAD, origin/main, origin/master, main, master).")
        return 0
    rows = all_rows(root, trunk, budgets)
    if mode == "--check":
        offenders = [row["branch"] for row in rows if row["over"]]
        print("\n".join(offenders), end="\n" if offenders else "")
        return 1 if offenders else 0
    width = max([len(row["branch"]) for row in rows] or [0])
    for row in rows:
        detail = "no common history with %s" % trunk if row.get("nobase") else describe(row, trunk, budgets)
        print("%-*s  %s" % (width, row["branch"], detail))
    for line in budgets["problems"] or ([] if rows else ["No local branches besides the trunk (%s)." % trunk]):
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
