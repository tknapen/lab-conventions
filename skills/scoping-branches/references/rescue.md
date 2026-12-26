# Rescuing an old, oversized branch

For a branch far over budget (weeks old, thousands of changed lines). The aim is
to get what is sound onto `main` in reviewable pieces and retire the branch —
not to merge it whole. Every step that changes history or a remote is proposed
to the user first.

1. **Freeze and preserve.** Stop adding work. `git tag archive/<branch> <branch>`
   so nothing can be lost, whatever follows.
2. **Inventory.** `git diff --stat main...<branch>` and `git log --oneline main..<branch>`.
   Sort every changed file into one of four piles and show the user the table:
   - *reusable code* — `src/`, `tests/`, `workflow/` that works;
   - *analysis state* — notebooks, configs, figures tied to an open question;
   - *superseded* — code `main` has since replaced;
   - *unknown* — cannot tell without running it.
3. **Check what still runs.** On the branch: `just check`. Record what fails;
   failing code is not re-landed as it stands.
4. **Re-land the reusable code in slices.** For each coherent piece: a fresh
   branch from `main` with a charter, bring the files over
   (`git checkout archive/<branch> -- <paths>`, or cherry-pick when commits are
   clean), make `just check` pass, open a small pull request. Order by
   dependency; merge each before starting the next.
5. **Move the open science into the record.** For each unfinished analysis on the
   branch, write a decision-log entry: the question, what was tried, where it
   stood, what is unresolved (`logging-decisions` skill). Notebooks worth keeping
   come over in their own pull request, labelled `exploratory`.
6. **Results that were produced from the branch** keep their provenance: tag the
   producing commit `result/<analysis>-<date>` before the branch goes.
7. **Retire.** When the piles are empty or deliberately left behind, delete the
   branch locally and, with the user's confirmation, on the remote. The
   `archive/` tag remains.

If the inventory shows the branch is mostly one coherent, working change, the
honest shortcut is to say so and let the user decide to merge it whole once —
then apply the scope rules from the next branch on.
