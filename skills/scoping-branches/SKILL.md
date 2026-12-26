---
name: scoping-branches
description: Keeps git branches small, short-lived, and single-purpose in agent-driven scientific projects - merge code continuously while the scientific claim stays gated elsewhere, one charter per branch, age/size/drift budgets, slicing large work before coding, one worktree per parallel task, tagging results, and rescuing old oversized branches. Use at the start of any task, when the session-start branch status reports over budget or no charter, when creating or switching branches, when work drifts outside the current branch's scope, when planning a change larger than about 500 lines, when opening or merging a pull request, when running parallel agents or worktrees, and when cleaning up or triaging old branches.
---

# Scoping branches

A branch grows old in a science project for one reason: merging feels like declaring the finding done, so the branch waits for the question to be settled. Remove that link and branches can be small.

## 1. Merge code, gate claims

- **Merging to the trunk (`main`) means "this code passes `just check`" — never "this finding is settled".**
- **Code lane:** reusable code (`src/`, `tests/`, `workflow/`) lands on `main` in small pull requests as soon as it is sound, while the analysis it serves is still open and labelled `exploratory`.
- **Claim lane:** whether a result holds lives in the decision log and the results notebook (open / candidate reading / settled), and is gated by the `checking-robustness` and `reporting-results` skills — not by a merge.
- Exploratory code that is abandoned is removed by a small pull request and logged as ruled out; it does not linger on a side branch.

## 2. One branch, one charter

One branch carries one question or one unit of work. Its **charter** is the first commit on the branch — an empty commit:

```text
charter: V1 vs V4 reversal response, six subjects, Wang atlas

Out: new regions of interest, haemodynamic-model changes, refactoring the GLM
Done when: results-notebook section + log entry + just check green
```

`just branch <name> "<scope>" "<out>" "<done when>"` creates the branch from fresh `main` and writes it. When a pull request is opened (as a draft, early), its description repeats the charter. Names: `analysis/<slug>`, `code/<slug>`, `fix/<slug>`; harness-assigned names (`claude/…`) are fine as they are.

**Work outside the charter is a fork.** Stop, say what was found, and propose a separate branch — never widen the current one, however small the detour looks.

## 3. Budgets

A branch is **over budget** when it is older than 7 days (since its first own commit), more than 500 changed lines from `main` (lockfiles excluded), or more than 20 commits behind `main`. Over budget is not forbidden; it obliges you to tell the user and offer: (a) merge the finished part now, (b) split into branches, (c) sync by **merging** `main` in — `git rebase` stays denied. Projects change the numbers, or exempt a declared long-lived branch, in a committed `.lab-branch-budget` (`max_days = 14`, `exempt = paper/*`); a long-lived branch is also recorded in the decision log (`reference/when-to-deviate.md`).

## 4. Slice before you code

If the plan for a task would exceed the size budget, decompose it **before writing code** into slices that each merge on their own — typically loader → model function → pipeline rule → results section, each with its tests — one branch and pull request per slice, merged before the next starts. Budgets only detect an oversized branch; slicing prevents it.

## 5. Every session starts with the branch status

A SessionStart hook prints one `[lab branch status]` line (`just branch-status` shows all branches). Before the first edit:

- Does the requested task fit the current charter? If not, new branch from fresh `main`.
- Over budget or no charter? Say so first, with the options above. Old branches: [references/rescue.md](references/rescue.md).
- Branch has nothing of its own, or its pull request already merged? Start the next task from fresh `main`; never keep building on a merged branch.

## 6. Parallel work: one worktree per task

Each concurrent agent or session gets its own branch **and** its own worktree, named after the task: `just worktree <name> "<scope>"` creates `../<project>-<name>`, initialises the `lab-conventions` submodule there (a fresh worktree has an empty submodule, which breaks the skills and hooks), links `data/raw`, re-runs the deploy, and writes the charter. Never create a worktree with bare `git worktree add` in a lab project. Merge finished branches one at a time; remove the worktree after its merge (`git worktree remove`). If two tasks must edit the same function, that is a sequencing problem, not a worktree problem — do them in order.

## 7. Tag results, delete branches

A branch is never the archive of "the version that made figure 3". Results pin their commit in the provenance header; a result that matters also gets a tag, `result/<analysis>-<YYYY-MM-DD>`. Merged branches are deleted. Abandoned branches get `git tag archive/<branch> <branch>` and are then deleted — recoverable, but no longer live. Deleting a remote branch and pushing tags are the user's to confirm.

## Who merges

You propose the merge; the user merges. A project may grant standing authority for code-lane pull requests (green `just check`, inside the charter, no claims) in its `CLAUDE.md`; without that line, ask.

## Checklist

- [ ] Branch status read; task fits the charter, or a new branch was proposed.
- [ ] Charter commit present; draft pull request description repeats it.
- [ ] Plan sliced if it would exceed the size budget; each slice merges alone.
- [ ] Sound code merged while the claim stays open in the log; nothing waits on "the result".
- [ ] After merge: branch deleted, worktree removed, results tagged where they matter.
