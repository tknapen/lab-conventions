# Templates

Copied into a project by `../deploy.sh` **only when the target file is missing** —
never overwritten. `settings.json` is the exception: when a project already has
one, deploy.sh adds the missing allow/deny entries and registers the lab's two
hooks, updating their commands in place when the template changes (user entries
are never removed).

| Template | Becomes | Canonical documentation |
|---|---|---|
| `CLAUDE.md` | `./CLAUDE.md` | imports `@lab-conventions/CORE.md`; fill the placeholders |
| `justfile` | `./justfile` | `reference/commands.md` (extracted from its code block) |
| `pyproject.toml` | `./pyproject.toml` | `reference/packaging.md` |
| `gitignore` | `./.gitignore` | `reference/project-layout.md` |
| `pre-commit-config.yaml` | `./.pre-commit-config.yaml` | `reference/code-quality.md` |
| `results_notebook.py` | `./notebooks/TEMPLATE_results.py` | `skills/interpretation-dashboards/` (six-slot results format; copy, don't edit) |
| `settings.json` | `./.claude/settings.json` | deny rules + PreToolUse hook wiring |
| `hooks/block_protected_writes.py` | referenced in place (vendored path) | deterministic deny: `data/raw/**`, lockfiles |
| `hooks/branch_status.py` | referenced in place; SessionStart hook, `--all` for every branch | `skills/scoping-branches/` (reports, never blocks; budgets in `.lab-branch-budget`) |

Manual fallback (what deploy.sh automates): create the tree from
`reference/project-layout.md`, copy the files above, symlink each
`skills/<name>` into `.claude/skills/`, `rules/` → `.claude/rules/lab`, and
`agents/branch-auditor.md` into `.claude/agents/`.
