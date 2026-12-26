# Skills

The lab's agent skills. `deploy.sh` symlinks each into a project's
`.claude/skills/`; Claude loads a skill's ~100-token description at startup and
the full SKILL.md only when its trigger fires (progressive disclosure).

| Skill | Fires when |
|---|---|
| `checking-robustness` | a result is about to become a headline claim |
| `reporting-results` | any result/statistic/null is stated |
| `interpretation-dashboards` | headline figures / results notebooks are made |
| `logging-decisions` | an analytic decision or fork is resolved |
| `persisting-data` | derived data is saved / formats chosen |
| `scientific-figures` | publication-quality plotting (per-panel craft) |
| `scoping-branches` | a task starts, a branch/worktree/pull request is made, or the branch status is over budget |
| `bootstrapping-project` | `/bootstrapping-project` (manual) — deploys this harness |

`scientific-figures` is adapted from Gilles de Hollander's skill
(<https://github.com/Gilles86/gilles-claude-skills>): the PyMC/bauer posterior
section is omitted; `references/figure_types.md` is included.

## External stable tools (not vendored)

| Tool | Role | Pointer |
|---|---|---|
| `/dataviz` (built-in) | chart form, colour system + palette validator, dashboard layout | referenced from `interpretation-dashboards` and `scientific-figures` |
| `superpowers` (obra plugin) | engineering process: brainstorming, plans, TDD, systematic debugging | install + precedence in `../reference/agent-tooling.md` |

Lab skills outrank both on anything science-conduct.
