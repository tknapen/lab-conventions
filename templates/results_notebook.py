#   Results-notebook template — the lab meeting, typeset.
#
#   Copy this file to notebooks/results_<analysis>.py and fill the slots. Do not edit
#   the template in place. Format and rationale: the interpretation-dashboards skill
#   (lab-conventions/skills/interpretation-dashboards/SKILL.md).
#
#   Reading rule this layout enforces: scrolling top to bottom WITHOUT opening any
#   accordion tells the complete story at headline level (~30 s per section); the
#   accordions hold the supporting views for the deep read.

import marimo

__generated_with = "0.26.1"
app = marimo.App(width="medium")


@app.cell
def _():
    import marimo as mo

    return (mo,)


@app.cell
def _(mo):
    # ── Provenance header (notebook level) ───────────────────────────────────
    # Fill from a src/ helper where possible (commit, date, dataset); never by hand
    # for the commit hash.
    mo.md(r"""
    # <Title: the question this notebook answers>

    **exploratory** · regime A (low-n / high-trial) · commit `<sha>` · <YYYY-MM-DD> ·
    dataset `<name / version>` · <author>

    **Context.** <Two or three sentences: what question, which data, which model —
    written for a colleague who missed the last three meetings.>
    """)


@app.cell
def _(mo):
    # ── TLDR = the list of section headlines ─────────────────────────────────
    # Every headline is an observation sentence (never a verdict), so this list IS
    # the summary. Keep it in sync with the section headlines below.
    mo.md(r"""
    ## In brief

    1. <Section 1 headline — a full sentence stating what was observed.>
    2. <Section 2 headline.>
    3. <Synthesis: what they add up to, and the fork that remains.>
    """)


@app.cell
def _(mo):
    # ── Section: slot 1 — assertion headline + badges ────────────────────────
    mo.md(r"""
    ## <Observation sentence: e.g. "Reversal response is larger in V1 than V4 in all six subjects">

    `exploratory` · `as expected`
    """)


@app.cell
def _(mo):
    # ── Slot 2 — question & expectation (written BEFORE the run; tier-scaled) ──
    mo.md(r"""
    **Question.** <What this section asks.>

    **Expectation (pre-run).** <One short paragraph for a gate run: what the run is
    for and what outcome would change the reading. Numbered predictions only at the
    claim tier.>
    """)


@app.cell
def _(mo):
    # ── Slot 3 — dashboard: schematic row + result, same plot function ───────
    # Replace the placeholder with a call into src/, e.g.
    #   from <project>.dashboards import reversal_dashboard
    #   dashboard = reversal_dashboard(result, schematics)      # cached in src/
    # Keep the visible core to roughly one screen, <= ~7 panels.
    dashboard = mo.md(
        "_Dashboard placeholder — schematic row (every competing hypothesis, null and "
        "underpowered included) above the real result, rendered by the same `src/` plot "
        "function; auto-derived verdict highlighted._"
    )
    dashboard


@app.cell
def _(mo):
    # ── Slot 4 — how to read this figure ─────────────────────────────────────
    mo.md(r"""
    **How to read this figure.**
    1. Start at <panel / row>: <what each small panel is>.
    2. Compare <A> with <B>: <what the difference encodes>.
    3. The key comparison is <X> vs <Y> — <which outcome means which world>.

    **Metric.** $\text{<metric>} = \ldots$ — <what it measures, its unit, ceiling and
    chance level>. References: <…>.
    """)


@app.cell
def _(mo):
    # ── Slot 5 — evidence & caveats, disconfirming FIRST; supporting views collapsed
    mo.md(r"""
    **Evidence & caveats.** <Disconfirming evidence first: the control that did not
    fire, the subjects going the other way, the specification where the effect
    vanishes — each caveat quantified, with its yardstick in the same sentence.>
    """)


@app.cell
def _(mo):
    # Supporting views for the deep read. Each value is a figure or table from src/.
    mo.accordion(
        {
            "Per-subject views": mo.md("_<every subject, same encoding as the dashboard>_"),
            "Specification curve": mo.md("_<the effect across the defensible analytic choices>_"),
            "Controls & diagnostics": mo.md("_<positive and negative controls, fit diagnostics>_"),
            "Method notes": mo.md("_<long-form method detail that would break the scan>_"),
        }
    )


@app.cell
def _(mo):
    # ── Slot 6 — candidate reading + the fork ────────────────────────────────
    mo.md(r"""
    **Candidate reading.** <"Consistent with …" — plus at least one alternative
    reading and what would distinguish them.>

    **The fork.** (a) <option + consequence> · (b) <…> · (c) <…>.
    Lightly held recommendation: <…>. The call is the user's.
    """)


@app.cell
def _(mo):
    # ── Synthesis (notebook level) ───────────────────────────────────────────
    mo.md(r"""
    ## <Synthesis headline: what the sections add up to>

    <Short synthesis across sections, then the fork that remains for the project.>

    Decision log: `docs/notes/<analysis>.log.md`.
    """)


if __name__ == "__main__":
    app.run()
