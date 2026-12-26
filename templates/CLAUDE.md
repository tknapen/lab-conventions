# Project: <PROJECT NAME>

<One-sentence description of what this project is.>

## Lab conventions

@lab-conventions/CORE.md

The core above is always loaded. Do **not** read the rest of `lab-conventions/` up
front — skills fire when relevant, `.claude/rules/` load per path, and
`lab-conventions/reference/` is read on demand (component map in CORE.md).

## Inference regime (declare one — see checking-robustness skill)

<!-- Pick and delete the other: -->
- **Regime A — low-n / high-trial** (psychophysics/NHP): within-subject inference, every subject shown, no MC correction over descriptive sweeps.
- **Regime B — population-level**: group inference primary, MC control over the tested family.

## What this project does

<Two or three sentences: the question, the data, the model.>

## Data

- `data/raw/` is a symlink to `<LAB STORAGE PATH>`. Read-only (enforced).
- <Subjects, acquisition details.>

## Common tasks

`just sync` (env from lockfiles) · `just check` (all gates) · `just pipeline` (Snakemake DAG) · `just log <analysis>` (decision-log entry) · `just branch <name> "<scope>"` (task branch + charter) · `just branch-status`

## Branches

<!-- Lab defaults; edit only to deviate. Budgets are changed in a committed `.lab-branch-budget`, not here. -->
- Scope budgets: lab defaults (7 days · 500 changed lines · 20 commits behind `main`).
- Merge authority: the user merges. <!-- or: "Claude may merge code-lane pull requests that pass `just check`, stay inside their charter, and state no claims." -->

## Project-specific overrides

<!-- Each override must name the lab rule it overrides and why. Delete if none. -->

None.

## Top of mind

<!-- Keep fresh; delete stale items. Tag active analyses exploratory/confirmatory. -->

- <Current analysis; status: exploratory. Decision log: docs/notes/<analysis>.log.md>
