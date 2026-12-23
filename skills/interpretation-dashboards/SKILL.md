---
name: interpretation-dashboards
description: Composes headline result figures as interpretation dashboards - the result juxtaposed with schematics of every competing hypothesis rendered through the same plot function, plus self-documenting text - and lays out the results notebook that houses them in the lab's fixed six-slot section format (assertion headline, expectation, dashboard, how-to-read, evidence, candidate reading). Use whenever creating or revising a headline or final figure, whenever a result enters a paper, talk, or decision, whenever building or writing up a results notebook or dashboard, and whenever a figure needs to communicate what a result means rather than only what was measured. Sits on top of the scientific-figures skill (which governs per-panel craft).
---

# Interpretation dashboards

A bare result figure asks the reader to simulate the alternatives in their head. A dashboard **renders** them — each through the *same plot function* as the result — so "which world is this?" becomes a visual match, not a feat of memory. Every headline analysis ships a dashboard, not a bare figure; exploratory plots are exempt.

## The three rules

1. **Schematics come from the result's own plot function, fed idealized data.** For each competing hypothesis, synthesize data embodying it and push it through the exact plot function used for the real result — never a hand-drawn cartoon. This buys comparability (same axes/encoding), honesty (shows what the method *would actually render*, noise and ceiling included), and method validation (if the idealized effect doesn't produce a visibly distinct plot, the analysis cannot detect it — learn that before a false claim). The generators are the same fixtures that test the analysis.
2. **Self-documenting.** On the figure or page: the **concept** (what is tested, why), **metric definitions** (each axis, its assumptions and ceilings), and an **auto-derived verdict** computed from the data (a classifier returning e.g. `same_operator` / `rotation` / `underpowered`), never asserted by hand. If reading it needs an external methods section, it is not done.
3. **Show the honest nulls.** The schematic row must include the null and the underpowered/uninformative cases, rendered like the live hypotheses — so a flat result reads as a *positive match to a named world*, not as absence. Distinguishing equivalence from failure-to-reject from underpowered is the row's first-class job.

## Layout and process

Schematic row (the menu of possible worlds) directly adjacent to the result in identical encoding; concept/metric text alongside; verdict highlighted; reading path *possibilities → reality → reading*. Process: (1) enumerate hypotheses incl. null + underpowered, one-line meaning each; (2) one generator per hypothesis → result plot function → schematic (reuse test fixtures); (3) real data through the same function; (4) compose. Panel craft: `scientific-figures` skill. Chart form, colour system, and dashboard-layout mechanics — especially for HTML/interactive outputs — the built-in `/dataviz` skill; its palette validator governs categorical colour choices.

## The results-notebook format: the lab meeting, typeset

The dashboard's home is a **narrated results notebook** (marimo). Its format is fixed so a reader learns it once and every notebook in the lab reads the same way — it is the lab-meeting moves of CORE, typeset. Analysis/exploratory notebooks are exempt; anything that communicates a result is not.

**Notebook level.**
- **Provenance header** (first cell): title · `exploratory`/`confirmatory` · inference regime · commit · date · dataset · author.
- **TLDR = the list of section headlines.** Because every headline is an assertion sentence (below), the table of contents *is* the summary — no separate abstract.
- **One section = one claim**, and the notebook has an arc: context → analyses → synthesis (what the sections add up to, and the fork that remains).

**Section level — six slots, always in this order.**
1. **Assertion headline** — a full sentence stating what was *observed*, never a verdict (language gates apply): "Reversal response is larger in V1 than V4 in all six subjects", not "V1 analysis". Badges beneath: `exploratory|confirmatory` · `as expected|not as expected|surprise`.
2. **Question & expectation** — what this section asks and what was expected, written pre-run and tier-scaled (one short paragraph for a gate run; numbered predictions only at the claim tier).
3. **Dashboard** — schematic row + result (the three rules above). *Single-screen core*: what is visible fits roughly one screen, ≤ ~7 visible panels.
4. **How to read this figure** — a numbered reading path: "start at …, compare …, the key comparison is … vs …". Metric equations (LaTeX in `mo.md`) and references live here.
5. **Evidence & caveats, disconfirming first** — the control that didn't fire, the subjects going the other way, the spec where the effect vanishes; every caveat quantified. Supporting views (raw / per-subject grids, specification curves, diagnostics, long method notes) sit in `mo.accordion`, collapsed.
6. **Candidate reading + the fork** — "consistent with …", at least one alternative reading, 2–4 options, the call deferred to the user.

**The two-speed read (mandatory).** Scrolling top to bottom without opening any accordion must yield the complete story at headline level in about 30 seconds per section; a deep read opens the accordions. Nothing essential collapsed, nothing merely supporting unfolded.

Mechanics: thin cells, all prose in `mo.md`, no analysis logic in the notebook (`src/` functions only), long renders cached, `just results <name>` exports the HTML. Standalone figure files are *exports* of the same `src/` functions — build artifacts, not the deliverable. A starter skeleton is deployed into every project as `notebooks/TEMPLATE_results.py` (source: `lab-conventions/templates/results_notebook.py`) — copy it, never edit it in place. Litmus test: a collaborator with no prior exposure follows question → competing hypotheses → result → candidate reading with no second document.

## Prose and captions: finite working memory

Narration follows the finite-working-memory rules (CORE): plain-language names with the
internal label given once in parentheses, every recurring term re-glossed in each section,
every number carrying its yardstick in the same sentence. "K5-own beats K5-own-shufPC by
+0.4e-4" fails; "each subject's own semantic axes beat their shuffled twin by +0.4×10⁻⁴
held-out R² — about twice the shared-axes residue, a tenth of what the human-judgment band
was worth" passes.

## Checklist

- [ ] Headline analyses ship a dashboard; schematics generated by the result's own plot function.
- [ ] Null + underpowered among the schematics; verdict auto-derived and framed as a candidate reading.
- [ ] Concept + metric text on the artifact; caveats shown, not dropped; absolute *and* relative views.
- [ ] Generators shared with test fixtures; lives in a narrated marimo notebook.
- [ ] Notebook: provenance header; TLDR is the headline list; every section headline an observation sentence with badges; six slots in order.
- [ ] Two-speed read passes: the 30-second scan tells the whole story; supporting views in accordions; ≤ ~7 visible panels and a numbered how-to-read path per dashboard.
- [ ] No bare config labels in prose or captions; terms re-glossed per section; numbers carry yardsticks.

A complete worked example (four-hypothesis covariance-rotation test, including its six-slot write-up): [references/worked-example.md](references/worked-example.md). Format prior art — Alley's assertion–evidence design, Shneiderman's overview-first/details-on-demand, Few's single-screen dashboards, Rule et al.'s notebook-narrative rules — is cited in `lab-conventions/REFERENCES.md`.
