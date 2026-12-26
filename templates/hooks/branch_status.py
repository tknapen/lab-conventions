#!/usr/bin/env python3
"""Branch scope status: the SessionStart hook and the `just branch-status` CLI.

Reports each branch against the lab's scope budgets (scoping-branches skill):
age since the branch's first own commit, changed lines against the trunk
(lockfiles excluded), commits behind the trunk, and the branch charter (the
first commit whose subject starts with "charter:").

  (no flag)  one status paragraph for the current branch (the SessionStart hook)
  --all      a table of every local branch
  --check    over-budget branch names, one per line; exit 1 if there are any

Budgets: the defaults below, overridden by `.lab-branch-budget` at the repo
root (lines like `max_days = 14`, `exempt = paper/*, release/*`), then by the
environment (LAB_BRANCH_MAX_DAYS, _MAX_LINES, _MAX_BEHIND, _EXEMPT).

Reads local refs only (never fetches), so "behind" is as of the last fetch.
Any internal error exits 0 without output: a status hook must never block a
session. Python 3.9 compatible (the stock macOS interpreter).
"""

import fnmatch
import os
import re
import subprocess
import sys
import time

DEFAULTS = {"max_days": 7, "max_lines": 500, "max_behind": 20, "exempt": ""}
MAX_BRANCHES = 60  # keeps the hook fast in repositories with many branches
TAG = "[lab branch status]"
NEW_BRANCH = 'just branch <name> "<scope>"'


def git(root, *args):
    done = subprocess.run(
        ["git", "-C", root] + list(args),
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        universal_newlines=True,
        timeout=15,
    )
    if done.returncode:
        raise RuntimeError(args)
    return done.stdout.strip()


def load_budgets(root):
    budgets = dict(DEFAULTS)
    try:
        with open(os.path.join(root, ".lab-branch-budget")) as handle:
            for line in handle:
                key, sep, value = line.split("#", 1)[0].partition("=")
                if sep and key.strip() in budgets:
                    budgets[key.strip()] = value.strip()
    except OSError:
        pass
    for key in budgets:
        from_env = os.environ.get("LAB_BRANCH_" + key.upper())
        if from_env is not None:
            budgets[key] = from_env
    for key in ("max_days", "max_lines", "max_behind"):
        try:
            budgets[key] = int(budgets[key])
        except (TypeError, ValueError):
            budgets[key] = DEFAULTS[key]
    budgets["exempt"] = [p.strip() for p in str(budgets["exempt"]).split(",") if p.strip()]
    return budgets


def trunk_ref(root):
    try:
        return git(root, "symbolic-ref", "--quiet", "--short", "refs/remotes/origin/HEAD")
    except RuntimeError:
        pass
    for ref in ("origin/main", "origin/master", "main", "master"):
        try:
            git(root, "rev-parse", "--verify", "--quiet", ref + "^{commit}")
            return ref
        except RuntimeError:
            continue
    return None


def measure(root, trunk, branch, budgets):
    behind, ahead = (int(n) for n in git(root, "rev-list", "--left-right", "--count", trunk + "..." + branch).split())
    stamps = git(root, "log", "--format=%ct", trunk + ".." + branch).split()
    days = int((time.time() - min(int(s) for s in stamps)) // 86400) if stamps else 0
    stat = git(root, "diff", "--shortstat", trunk + "..." + branch, "--", ".", ":(exclude)*.lock")
    lines = sum(int(n) for n in re.findall(r"(\d+) (?:insertion|deletion)", stat))
    charters = git(root, "log", "--reverse", "-i", "--grep=^charter:", "--format=%s", trunk + ".." + branch)
    charter = re.sub(r"(?i)^charter:\s*", "", charters.splitlines()[0]) if charters else ""
    exempt = any(fnmatch.fnmatch(branch, pattern) for pattern in budgets["exempt"])
    over = []
    if not exempt:
        if days > budgets["max_days"]:
            over.append("age")
        if lines > budgets["max_lines"]:
            over.append("size")
        if behind > budgets["max_behind"]:
            over.append("drift")
    return {"branch": branch, "days": days, "ahead": ahead, "behind": behind, "lines": lines,
            "charter": charter, "exempt": exempt, "over": over}


def all_branches(root, trunk, budgets):
    trunk_name = trunk.split("/", 1)[1] if trunk.startswith("origin/") else trunk
    names = git(root, "for-each-ref", "--sort=-committerdate", "--format=%(refname:short)", "refs/heads").splitlines()
    rows = []
    for name in names[:MAX_BRANCHES]:
        if name == trunk_name:
            continue
        try:
            rows.append(measure(root, trunk, name, budgets))
        except (RuntimeError, ValueError):
            continue  # e.g. no common history with the trunk
    return trunk_name, rows


def describe(row, trunk, budgets):
    charter = 'charter: "%s"' % row["charter"] if row["charter"] else "NO CHARTER"
    fetched = " (as last fetched)" if trunk.startswith("origin/") else ""
    facts = "%s · %d days old · %d ahead / %d behind %s%s · %d changed lines" % (
        charter, row["days"], row["ahead"], row["behind"], trunk, fetched, row["lines"])
    limits = "%d days · %d lines · %d behind" % (budgets["max_days"], budgets["max_lines"], budgets["max_behind"])
    if row["exempt"]:
        return "%s · exempt from budgets (declared long-lived in .lab-branch-budget)" % facts
    if row["over"]:
        return "%s · OVER BUDGET on %s (budget: %s)" % (facts, ", ".join(row["over"]), limits)
    return "%s · within budget (%s)" % (facts, limits)


def hook_text(root, trunk, budgets):
    trunk_name, rows = all_branches(root, trunk, budgets)
    current = git(root, "branch", "--show-current")
    mine = next((row for row in rows if row["branch"] == current), None)
    if not current:
        text = "Detached HEAD. Create a task branch before committing: %s." % NEW_BRANCH
    elif current == trunk_name:
        text = ("On %s, the trunk. Start new work on a task branch from fresh %s with a charter: %s."
                % (trunk_name, trunk_name, NEW_BRANCH))
    elif mine is None:
        text = "Branch %s shares no history with %s; scope budgets not computed." % (current, trunk)
    elif mine["ahead"] == 0:
        text = ("Branch %s has no commits of its own (new, or its work is already on %s). If its pull request "
                "was merged, start the next task from fresh %s (%s); otherwise write its charter before the "
                "first change." % (current, trunk_name, trunk_name, NEW_BRANCH))
    else:
        text = "Branch %s — %s." % (current, describe(mine, trunk, budgets))
        if mine["over"] or not mine["charter"]:
            text += (" Before adding work here, tell the user and follow the scoping-branches skill: merge the "
                     "finished part, split, or start a fresh branch (old branches: its references/rescue.md).")
        else:
            text += " Check the requested task fits this charter; out-of-scope work goes on a new branch."
    others = [row["branch"] for row in rows if row["over"] and row["branch"] != current]
    if others:
        shown = ", ".join(others[:5]) + (" and %d more" % (len(others) - 5) if len(others) > 5 else "")
        text += " Other local branches over budget: %s (`just branch-status`)." % shown
    return "%s %s" % (TAG, text)


def table(rows, trunk, budgets):
    if not rows:
        return "No local branches besides the trunk (%s)." % trunk
    width = max(len(row["branch"]) for row in rows)
    out = ["%-*s  %s" % (width, row["branch"], describe(row, trunk, budgets)) for row in rows]
    return "\n".join(out)


def main(argv):
    mode = argv[1] if len(argv) > 1 else "--hook"
    start = os.getcwd() if mode in ("--all", "--check") else os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    root = git(start, "rev-parse", "--show-toplevel")
    trunk = trunk_ref(root)
    if trunk is None:
        return 0
    budgets = load_budgets(root)
    if mode == "--all":
        print(table(all_branches(root, trunk, budgets)[1], trunk, budgets))
    elif mode == "--check":
        offenders = [row["branch"] for row in all_branches(root, trunk, budgets)[1] if row["over"]]
        if offenders:
            print("\n".join(offenders))
            return 1
    else:
        print(hook_text(root, trunk, budgets))
    return 0


if __name__ == "__main__":
    try:
        code = main(sys.argv)
    except Exception:  # a status report must never block a session
        code = 0
    sys.exit(code)
