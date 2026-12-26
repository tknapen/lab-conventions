# References — prior art behind the "how we reason" conventions

The inference-and-judgment conventions (`CORE.md` and the reasoning skills) rest on
established methodology. The convention files cite these by short name; the full
sources live here.

| Idea | Source |
|---|---|
| Researcher degrees of freedom / **garden of forking paths** — minor analytic choices manufacture findings | Gelman & Loken 2013; [FORRT glossary](https://forrt.org/glossary/english/garden_of_forking_paths/) |
| **Multiverse analysis** / **specification curve** — run the reasonable analytic choices, report how the conclusion moves | [Multiverse analysis (Wikipedia)](https://en.wikipedia.org/wiki/Multiverse_analysis); Steegen et al. 2016; Simonsohn et al. 2020 |
| **Many analysts, one dataset** — 70 teams, one fMRI dataset, materially divergent conclusions | [Botvinik-Nezer et al., *Nature* 2020](https://www.nature.com/articles/s41586-020-2314-9); [Silberzahn et al. 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC9971968/) |
| **Blind analysis** — design the analysis before seeing the answer, to defuse confirmation bias (standard in particle physics / cosmology) | [MacCoun & Perlmutter 2017](https://novel-coronavirus.onlinelibrary.wiley.com/doi/abs/10.1002/9781119095910.ch15); [Berkeley News 2015](https://news.berkeley.edu/2015/10/08/blind-analysis-could-reduce-bias-in-social-science-research/) |
| **Sensitivity analysis / E-values** — quantify how much an unmodelled assumption would have to bite to overturn a claim | [VanderWeele & Ding 2017 (E-value)](https://content.sph.harvard.edu/wwwhsph/sites/603/2017/08/EValue_Preprint.pdf) |
| **Positive & negative controls** as analysis sanity checks; **good-enough practices** | [Wilson et al., *Good enough practices in scientific computing* 2017](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5480810/) |
| **Always plot the data** — identical summary statistics, wildly different data | [Anscombe's quartet](https://en.wikipedia.org/wiki/Anscombe's_quartet); [Datasaurus dozen (Matejka & Fitzmaurice 2017)](https://www.research.autodesk.com/publications/same-stats-different-graphs/) |
| **Exploratory vs confirmatory**; **HARKing**; preregistration | [Preregistration (Wikipedia)](https://en.wikipedia.org/wiki/Preregistration_(science)); Nosek et al. 2018; Kerr 1998 (HARKing) |
| **Provenance-as-narrative** — a complete record of the reasoning is part of reproducibility | [The Turing Way](https://book.the-turing-way.org/reproducible-research/reproducible-research/) |
| **Reporting completeness** for neuroimaging | [COBIDAS — Nichols et al. 2017](https://www.humanbrainmapping.org/files/2016/COBIDASreport.pdf) |
| **LLM-analyst overconfidence / premature commitment** in interactive analysis | [IDA-Bench 2025](https://arxiv.org/pdf/2505.18223); ["LLMs are overconfident and amplify human bias" 2025](https://arxiv.org/pdf/2505.02151) |

## Prior art behind the results-notebook format (`interpretation-dashboards` skill)

| Idea | Source |
|---|---|
| **Notebook as computational narrative** — context → steps → interpretation; most shared notebooks lack explanatory text | [Rule et al. 2019, *Ten simple rules for writing and sharing computational analyses in Jupyter Notebooks*](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6657818/) |
| **Assertion–evidence design** — a section headline is a full-sentence assertion backed by visual evidence, not a topic label; measured comprehension gains (and Farkas's critique) | [Alley, Penn State guidelines](https://writing.engr.psu.edu/research.html); Garner & Alley 2009; [Farkas 2010](https://faculty.washington.edu/farkas/dfpubs/Farkas-Assessment%20Of%20Alleys%20Slide%20Design.pdf) |
| **Answer first, then grouped support**; question/expectation stated before the answer (SCQA) | Minto, *The Pyramid Principle*; [overview](https://untools.co/minto-pyramid/) |
| **Overview first, zoom and filter, details-on-demand** — the two-speed read | [Shneiderman 1996, *The Eyes Have It*](https://webspace.science.uu.nl/~telea001/uploads/VACourse/Shneiderman96.pdf) |
| **Single-screen core**, ≤ ~7 visible elements, every number beside its yardstick | Few, *Information Dashboard Design* (2006); [review](https://uxmatters.com/mt/archives/2007/04/book-review-information-dashboard-design.php) |
| **Structured provenance header + TLDR**, analyses peer-reviewed like code | [Airbnb Knowledge Repo](https://medium.com/airbnb-engineering/875d73eff091) |

## Prior art behind branch scope (`scoping-branches` skill)

| Idea | Source |
|---|---|
| **Trunk-based development** — small batches merged to the trunk often; long-lived branches track with worse delivery and reliability | [DORA capability page](https://dora.dev/capabilities/trunk-based-development/) |
| **Small changes** — one self-contained change per review; split large ones before writing them | [Google engineering practices, *Small CLs*](https://google.github.io/eng-practices/review/developer/small-cls.html) |
| **One task, one branch, one worktree per agent**; merge finished branches one at a time | [Real Python, *Git worktrees for AI agents*](https://realpython.com/git-worktree-ai-agents/) |

The lab-specific addition is the decoupling these assume but science lacks by default: merging certifies the code, never the claim.
