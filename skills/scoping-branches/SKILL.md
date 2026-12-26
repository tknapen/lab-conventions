---
name: scoping-branches
description: The branch lifecycle for agent-driven scientific projects, where each git event triggers a duty - plan when a branch opens (charter and decision-log entry), stay in scope and within age and size budgets while working, validate and audit before a merge (branch report, independent auditor), and audit the claim before a result is tagged. Use when the session-start branch status reports over budget, no charter, or an already-merged branch; when the task does not fit the current branch; when creating branches or worktrees; when planning a change larger than the size budget; when opening a pull request or asking for a merge; when a result is about to be shared or tagged; when running parallel agents; and when triaging old branches.
---

# Scoping branches

A branch grows old in a science project for one reason: merging feels like declaring the finding done, so the branch waits for the question to be settled. Remove that link and branches can be small — and each branch event becomes a fixed point for planning or auditing. The table is the checklist.

| Event | Your duty | Output | Decided by |
|---|---|---|---|
| Open a branch | Plan | Charter and first log entry; slices if above the size budget | the user, where scope is a fork |
| Work | Stay in scope | A fork when work falls outside the charter | the user |
| Ask for a merge | Validate and audit | `just check`, branch report, independent auditor | — |
| Merge | Record | One log line; branch deleted | the user merges |
| Tag a result | Audit the claim | Independent auditor, annotated `result/…` tag | the user adjudicates |
| Session start | Check state | Act on the `[lab branch status]` line | — |

**Two lanes.** A merge means the *code* was audited and passes `just check` — never "this finding is settled". Reusable code (`src/`, `tests/`, `workflow/`) lands on `main` in small pull requests while the analysis it serves is still open and labelled `exploratory`; abandoned exploratory code is removed by a small pull request and logged as ruled out. Whether a *claim* holds lives in the decision log and the results notebook, is gated by the `checking-robustness` and `reporting-results` skills, and is marked by a result tag.

## 1. Open: charter and plan

One branch carries one question or one unit of work. Its **charter** is an empty commit, written before the first change:

```text
charter: V1 vs V4 reversal response, six subjects, Wang atlas

Out: new regions of interest, haemodynamic-model changes, refactoring the GLM
Done when: results-notebook section + log entry + just check green
Log: docs/notes/reversal.log.md
```

Start from the fresh trunk with `git fetch origin && git switch --no-track -c <name> origin/main`, then write the charter with `git commit --allow-empty -m "charter: <scope>" -m "Out: …"` and so on (`just branch <name> "<scope>"` does both where the justfile has it). Any branch name works.

- **An analysis branch names its decision log.** The first entry made on the branch holds the question and the expectation, written before the first run (`logging-decisions`). Code-only branches have no `Log:` line.
- **Slice before you code.** A plan above the size budget is first decomposed into slices that each merge on their own (loader, model function, pipeline rule, results section — each with its tests), one branch and pull request per slice, merged before the next starts.
- **Cannot create a branch here** (an assigned branch in a cloud session, a denied command)? Say so. If the assigned branch has nothing unmerged, bring it up to the trunk and write the new charter on it; otherwise leave the new work uncommitted and ask.

## 2. Work: stay in scope and in budget

- **Work outside the charter is a fork:** stop, say what was found, and propose a separate branch. Exception: a fix of a few lines in a file the branch already touches, changing no behaviour and no analytic choice, may ride along if the branch report lists it.
- **Two budgets:** *age* since the branch's first own commit, and *size* in changed lines of code and prose against the trunk (data files, lockfiles, and `results/` are not counted). The status line states the limits. Over budget is not forbidden; it obliges you to tell the user and offer: merge the finished part, split, or sync by **merging** the trunk in (`git rebase` stays denied). A committed `.lab-branch-budget` changes the limits (`max_days`, `max_lines`), adds uncounted paths (`exclude`), or declares a long-lived branch (`exempt`; `reference/when-to-deviate.md`).

## 3. Ask for a merge: validate and audit

Before asking: run `just check`, call the `branch-auditor` subagent with the branch name only (not your summary), and write the **branch report** — [references/branch-report.md](references/branch-report.md). The auditor's report is pasted whole, never condensed; your own view goes beneath it. You propose; the user merges. A project may grant standing authority for code-lane pull requests (nothing outside the charter, green `just check`, no claims) in its `CLAUDE.md`; without that line, ask. After the merge: one line in the decision log, branch deleted, worktree removed.

## 4. Tag a result: audit the claim

A result that leaves the working session — a lab meeting, a manuscript figure, a shared report — gets an annotated tag `result/<analysis>-<date>` carrying its status. The gate before proposing one (checklists, `branch-auditor` in claim mode, the user's adjudication in the log, commit on the trunk) and the message format: [references/result-tag.md](references/result-tag.md). A tag records the status the user set; it never upgrades one.

## 5. Session start, parallel work, old branches

A SessionStart hook prints one `[lab branch status]` line for the current branch (`python3 lab-conventions/templates/hooks/branch_status.py --all` lists every branch). Act on it before the first edit:

- **Over budget:** say so first, with the options above. Old branches: [references/rescue.md](references/rescue.md).
- **No charter, or a named log with no entry:** write it, or ask what the branch is for.
- **Already merged, or no commits of its own:** start from the fresh trunk.
- **The task does not fit the charter:** a new branch.

**One worktree per parallel task**, each with its own branch; two tasks that must edit the same function are done in order, not in parallel. A new worktree has an empty `lab-conventions` submodule (its session says `NOT LOADED`): run `git submodule update --init && ./lab-conventions/deploy.sh` in it. **A branch is not an archive:** merged branches are deleted; abandoned ones get `git tag archive/<branch> <branch>` first. Deleting a remote branch and pushing tags are the user's to confirm.
