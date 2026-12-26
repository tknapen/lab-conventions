# Agent tooling — recommended companions

The lab conventions govern *how we do science* and the build gates. Two external
tools pair well with them. Neither is vendored or auto-installed; both are
recommended per member.

## Precedence

On anything science-conduct — forks, language, reporting, robustness, logging —
`CORE.md` and the lab skills win. Companion tooling governs *engineering process*
and *chart mechanics*; where it tensions with a lab convention, the convention
stands (see `when-to-deviate.md`).

## superpowers (obra) — engineering-process skills

A community skill library for Claude Code: structured brainstorming before
building, writing and executing plans, test-driven development, systematic
debugging, subagent-driven work. It makes the *software* side of an analysis
project more disciplined; it says nothing about inference, which is CORE's job.

```text
/plugin marketplace add obra/superpowers-marketplace
/plugin install superpowers@superpowers-marketplace
```

Verify with `/help` (look for `/superpowers:` commands). Its skills fire on their
own triggers alongside ours; the lab's fork protocol still applies inside any
superpowers workflow (a brainstorm that reaches an analytic fork stops and asks).
Its worktree and branch-finishing skills are subordinate to the lab's
`scoping-branches` skill: charter first, budgets apply, sync by merge (rebase is
denied here), and the user merges unless the project `CLAUDE.md` says otherwise.
A worktree it creates needs `git submodule update --init && ./lab-conventions/deploy.sh`
once before the conventions load there.

## /dataviz — chart form, colour, dashboard layout

A built-in skill that fires on any chart/dashboard work in any medium: a form
heuristic for choosing the encoding, a colour system with a runnable palette
validator, mark specs, and dashboard-layout rules. Use it for HTML/interactive
dashboards and for categorical-colour decisions; the `scientific-figures` skill
remains the house style for publication matplotlib panels and wins on conflicts
(typography, despining, physical size).
