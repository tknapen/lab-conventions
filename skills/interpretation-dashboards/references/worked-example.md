# Worked example — the forward/backward covariance rotation test

The question "are the forward and backward second-moment representations the *same
operator*, a *rotation*, or *independent*?" has four named worlds. Each is one small
synthetic covariance pair fed to the same alignment-vs-ceiling plot used for the
real result:

| Hypothesis | Idealized data | Schematic signature |
|---|---|---|
| Same operator | identical covariance both directions | cross line sits *on* the within-direction ceiling |
| Rotation | same eigenvalue spectrum, orthogonal leading eigenvectors | cross line *below* a high ceiling |
| Independent | different spectrum and eigenvectors | cross and ceiling both low/divergent |
| Underpowered | near-chance ceiling (weak signal) | ceiling ≈ chance floor; no verdict possible |

Rendered beside the real cohort line and the auto-derived verdict, a reader with no
prior exposure sees immediately that the data sits on the *same-operator* template —
and that "rotation" was a real, detectable alternative that did not occur, not a
possibility the method was blind to.

## The same analysis typeset in the six-slot section format

1. **Headline:** *Forward and backward second-moment representations align to within
   the within-direction ceiling in all six subjects.* — badges: `confirmatory` · `as expected`.
2. **Question & expectation:** Are the two directions the same operator, a rotation, or
   independent? Expected (written pre-run): same operator, because the stimulus
   statistics are direction-symmetric; a rotation would have been the interesting surprise.
3. **Dashboard:** the four-world schematic row above the real cohort line; verdict
   `same_operator` highlighted. Five visible panels.
4. **How to read:** (1) start at the schematic row — each small panel is one possible
   world; (2) find the cross-direction line relative to the ceiling in each; (3) the key
   comparison is the *real* panel's cross line against the *same-operator* template:
   on the ceiling means same operator, below a high ceiling means rotation.
5. **Evidence & caveats, disconfirming first:** subject 4's cross line sits 0.03
   below ceiling (the only gap; ceiling 0.81, chance 0.0) — within its resampling
   band, but the one place a weak rotation could hide. Accordion: per-subject panels ·
   specification curve over the ridge-penalty and PC-count axes · ceiling-estimation
   diagnostics.
6. **Candidate reading + fork:** consistent with a shared operator; the alternative
   is a small rotation below this dataset's resolution. Options: (a) accept and move
   on; (b) a targeted power analysis for rotations of the size subject 4 could hide;
   (c) replicate on the held-out session. The call is the user's.
