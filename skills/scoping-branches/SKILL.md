---
name: scoping-branches
description: Keeps git branches small, short-lived, and single-purpose in agent-driven scientific projects - merge code continuously while the scientific claim stays gated elsewhere, one charter per branch, age and size budgets, slicing large work before coding, one worktree per parallel task, and rescuing old oversized branches. Use when the session-start branch status reports over budget, no charter, or an already-merged branch; when the requested task does not fit the current branch; when creating or switching branches or worktrees; when planning a change larger than the size budget; when opening or merging a pull request; when running parallel agents; and when cleaning up or triaging old branches.
---

# Scoping branches

A branch grows old in a science project for one reason: merging feels like declaring the finding done, so the branch waits for the question to be settled. Remove that link and branches can be small.

## 1. Merge code, gate claims

- **Merging to the trunk (`main`) means "this code passes `just check`" — never "this finding is settled".**
- **Code lane:** reusable code (`src/`, `tests/`, `workflow/`) lands on `main` in small pull requests as soon as it is sound, while the analysis it serves is still open and labelled `exploratory`. Abandoned exploratory code is removed by a small pull request and logged as ruled out.
- **Claim lane:** whether a result holds lives in the decision log and the results notebook, gated by the `checking-robustness` and `reporting-results` skills — not by a merge.

## 2. One branch, one charter

One branch carries one question or one unit of work. Its **charter** is an empty commit, written before the first change:

```text
charter: V1 vs V4 reversal response, six subjects, Wang atlas

Out: new regions of interest, haemodynamic-model changes, refactoring the GLM
Done when: results-notebook section + log entry + just check green
```

Start a task from the fresh trunk: `git fetch origin && git switch --no-track -c <name> origin/main`, then `git commit --allow-empty -m "charter: <scope>" -m "Out: …" -m "Done when: …"` (`just branch <name> "<scope>"` does both where the justfile has it). A draft pull request repeats the charter. Any branch name works.

- **Work outside the charter is a fork:** stop, say what was found, and propose a separate branch. Exception: a fix of a few lines in a file the branch already touches, changing no behaviour and no analytic choice, may ride along if the pull-request description lists it.
- **Cannot create a branch here** (an assigned branch in a cloud session, a denied command)? Say so. If the assigned branch has nothing unmerged, bring it up to the trunk and write the new charter on it; otherwise leave the new work uncommitted and ask.

## 3. Two budgets: age and size

**Age** counts from the branch's first own commit; **size** is changed lines of code and prose against the trunk (data files, lockfiles, and `results/` are not counted). The status line states the limits. Over budget is not forbidden; it obliges you to tell the user and offer: merge the finished part now, split into branches, or — for a branch far behind — sync by **merging** the trunk in (`git rebase` stays denied). A project changes the limits or declares a long-lived branch in a committed `.lab-branch-budget` (`max_days = 14`, `max_lines = 800`, `exclude = docs/api/`, `exempt = paper/*`; see `reference/when-to-deviate.md`).

**Slice before you code.** If a plan would exceed the size budget, decompose it first into slices that each merge on their own — typically loader → model function → pipeline rule → results section, each with its tests — one branch and pull request per slice, merged before the next starts.

## 4. The session-start status line

A SessionStart hook prints one `[lab branch status]` line for the current branch (`python3 lab-conventions/templates/hooks/branch_status.py --all` lists every branch). Act on it before the first edit:

- **Over budget:** say so first, with the options above. Old branches: [references/rescue.md](references/rescue.md).
- **No charter:** write one, or ask what the branch is for.
- **Already merged, or no commits of its own:** start from the fresh trunk.
- **The task does not fit the charter:** a new branch.

## 5. Parallel work, and cleaning up

- **One worktree per parallel task**, each with its own branch. A new worktree has an empty `lab-conventions` submodule, and a session there says `[lab conventions] NOT LOADED`: `git submodule update --init && ./lab-conventions/deploy.sh` inside it loads the conventions and links `data/raw`. Two tasks that must edit the same function are done in order, not in parallel.
- **A branch is not an archive.** Results pin their commit in the provenance header; tag a result that matters. Merged branches are deleted; abandoned ones get `git tag archive/<branch> <branch>` first. Deleting a remote branch and pushing tags are the user's to confirm.
- **Who merges:** you propose, the user merges. A project may grant standing authority for code-lane pull requests (green `just check`, inside the charter, no claims) in its `CLAUDE.md`; without that line, ask.

## Checklist

- [ ] Status line read and acted on; the task fits the charter, or a new branch was proposed.
- [ ] Charter commit present; the pull request repeats it and lists any ride-along fix.
- [ ] Work above the size budget was sliced; sound code merges while the claim stays open in the log.
- [ ] After merge: branch deleted, worktree removed, results that matter tagged.
