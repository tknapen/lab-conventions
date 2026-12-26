# Commands

Every project ships a `justfile` with a standard set of targets. The vocabulary is shared across the lab so anyone (and Claude) can drop into any repo and run `just sync && just check` without reading the README.

*Why:* `just` is the only task runner in the lab. Not `make`, not `[project.scripts]`, not hand-rolled bash. One vocabulary, one tool.

## The canonical `justfile`

```just
# justfile — see lab-conventions/reference/commands.md
set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

# --- environment ---------------------------------------------------------

# Sync the full environment (uv + pixi if present)
sync:
    @if [ -f pixi.lock ]; then pixi install --locked; fi
    uv sync --locked

# Update lockfiles (run when pyproject.toml changes)
lock:
    uv lock
    @if [ -f pyproject.toml ] && grep -q '\[tool.pixi' pyproject.toml; then pixi install; fi

# --- code quality --------------------------------------------------------

lint:
    uv run ruff check --fix
    uv run ruff format

typecheck:
    uv run pyrefly check src

# --- tests ---------------------------------------------------------------

test *args:
    uv run pytest {{args}}

test-slow:
    uv run pytest -m slow

# --- notebooks -----------------------------------------------------------

notebook name:
    uv run marimo edit notebooks/{{name}}.py

notebook-check:
    uv run marimo check --strict notebooks/

# Export marimo notebooks to .ipynb for collaborators (rare)
notebook-export name:
    uv run marimo export ipynb notebooks/{{name}}.py -o shared/{{name}}.ipynb

# Export a results notebook to shareable HTML (six-slot format: interpretation-dashboards skill; start from notebooks/TEMPLATE_results.py)
results name:
    uv run marimo export html notebooks/{{name}}.py -o results/{{name}}.html

# --- the gate ------------------------------------------------------------

# Run everything CI runs. If this passes, you're done.
check: lint typecheck test notebook-check
    @echo "All checks passed."

# --- pipelines -----------------------------------------------------------

# Dry-run the workflow DAG
pipeline-dry:
    uv run snakemake -n

# Run the workflow
pipeline cores="8":
    uv run snakemake --cores {{cores}} --use-apptainer

# Submit the workflow to SLURM
pipeline-slurm jobs="50":
    uv run snakemake --executor slurm --jobs {{jobs}} \
        --workflow-profile profiles/slurm

# --- doing science -------------------------------------------------------

# Append a stamped decision-log entry for an analysis (see the logging-decisions skill).
# Opens $EDITOR on docs/notes/<analysis>.log.md with a dated, commit-stamped header.
log analysis:
    #!/usr/bin/env bash
    set -euo pipefail
    f="docs/notes/{{analysis}}.log.md"
    mkdir -p "$(dirname "$f")"
    {
      echo ""
      echo "## $(date -u +%Y-%m-%d) · commit $(git rev-parse --short HEAD) · exploratory"
      echo ""
      echo "**Question.** "
      echo "**Decision.** "
      echo "**Alternatives considered.** "
      echo "**Why.** "
      echo "**Ruled out.** "
      echo "**Open questions.** "
      echo "**Status.** Candidate reading: …  (the call is the user's)"
    } >> "$f"
    "${EDITOR:-nano}" "$f"

# Run the inferential-robustness sweep for an analysis (see the checking-robustness skill).
# Expects a workflow/multiverse.smk parameterized over the analytic-choice axes;
# emits a specification-curve figure under figures/<analysis>/.
multiverse analysis cores="8":
    uv run snakemake -s workflow/multiverse.smk \
        --config analysis={{analysis}} --cores {{cores}}

# --- branches (see the scoping-branches skill) ---------------------------

# Show every local branch against the scope budgets (age, changed lines, commits behind)
branch-status:
    @python3 lab-conventions/templates/hooks/branch_status.py --all

# Start a task branch from fresh main with its charter: just branch analysis/foo "scope" "out of scope" "done when"
branch $name $scope $out="(not stated)" $donewhen="(not stated)":
    #!/usr/bin/env bash
    set -euo pipefail
    git fetch --quiet origin 2>/dev/null || echo "could not fetch origin: branching from the trunk as last fetched"
    trunk="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)"
    git rev-parse --verify --quiet "$trunk^{commit}" >/dev/null || trunk=main
    git switch --no-track -c "$name" "$trunk"
    git commit --quiet --allow-empty -m "charter: $scope" -m "Out: $out" -m "Done when: $donewhen"
    git log -1 --format='%D%n%B'

# The same in its own worktree beside the project: one worktree per parallel task
worktree $name $scope $out="(not stated)" $donewhen="(not stated)":
    #!/usr/bin/env bash
    set -euo pipefail
    git fetch --quiet origin 2>/dev/null || echo "could not fetch origin: branching from the trunk as last fetched"
    trunk="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)"
    git rev-parse --verify --quiet "$trunk^{commit}" >/dev/null || trunk=main
    here="$PWD"; dir="../$(basename "$PWD")-${name//\//-}"
    git worktree add --no-track -b "$name" "$dir" "$trunk"
    cd "$dir"
    git submodule update --init --quiet
    if [ -L "$here/data/raw" ] && [ ! -e data/raw ]; then mkdir -p data && ln -s "$(cd "$here/data/raw" && pwd -P)" data/raw; fi
    ./lab-conventions/deploy.sh >/dev/null || echo "The doctor found problems: run ./lab-conventions/deploy.sh --check in $dir"
    git commit --quiet --allow-empty -m "charter: $scope" -m "Out: $out" -m "Done when: $donewhen"
    echo "Worktree ready at $dir (branch $name). Next: cd $dir && just sync"

# --- docs ----------------------------------------------------------------

docs:
    quarto render docs/

docs-preview:
    quarto preview docs/

# --- maintenance ---------------------------------------------------------

# Clean caches and build artifacts. Does NOT touch data/.
clean:
    rm -rf .pytest_cache .ruff_cache .mypy_cache .hypothesis htmlcov dist build
    find . -type d -name __pycache__ -exec rm -rf {} +

# Install pre-commit hooks
hooks:
    uv run pre-commit install

# Validate that pixi.lock and uv.lock match pyproject.toml
verify-locks:
    uv lock --check
    @if [ -f pixi.lock ]; then pixi install --locked --dry-run; fi
```

## Hard rules

- Every project has a `justfile`. No exceptions.
- `just sync`, `just check`, `just test`, `just lint` are reserved names with the meanings above. Don't redefine them.
- `just check` is the gate. If it passes, the work is done; if it fails, the work isn't.
- New project-specific recipes go below the standard ones, separated by a comment.

*Why:* "run `just check`" is the lab's equivalent of "run the tests". Universal vocabulary kills onboarding friction.

## CI mirrors the justfile

The CI workflow is essentially `just check` plus a matrix:

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.12", "3.13"]
    steps:
      - uses: actions/checkout@v6
      - uses: astral-sh/setup-uv@v8
        with:
          enable-cache: true
          cache-dependency-glob: "uv.lock"
      - run: uv python install ${{ matrix.python-version }}
      - uses: extractions/setup-just@v3
      - run: just sync
      - run: just check
```

*Why:* one source of truth (the justfile) means "passes on my machine" implies "passes in CI". No CI-only commands.

## One-off scripts: PEP 723 inline metadata

For scripts that live outside any project — reviewer-2 responses, "make this one figure", reanalysis requests — use **PEP 723 inline metadata**:

```python
#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# dependencies = [
#   "nibabel",
#   "numpy",
#   "matplotlib",
# ]
# ///
"""Figure 3: contrast response function fits per ROI."""
import nibabel as nib
import numpy as np
import matplotlib.pyplot as plt
...
```

`chmod +x figure_3.py && ./figure_3.py`. No virtual environment to manage; uv handles it. Lock with `uv lock --script figure_3.py` if you need exact pinning for archival.

*Why:* the script is self-contained, version-control-friendly, and runnable from a fresh machine without any setup. The right shape for paper-companion scripts and reviewer responses.

## Gotchas

- `just`'s default shell is `sh`; the `set shell := ["bash", "-euo", "pipefail", "-c"]` line at the top makes it bash with strict mode. Always include it.
- `just` arguments are positional; named args use `=`. `just pipeline cores=16` works; `just pipeline 16` also works.
- `just --list` only shows recipes without `_` prefix. Use `_private-helper:` for internal recipes.
