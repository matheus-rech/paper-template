# paper-template

A cloneable, config-driven Quarto/Rmd workspace for survey-weighted observational papers. One parameterised analysis document, one shared R analysis library, one YAML file per manuscript.

**Coauthor guide:** https://matheus-rech.github.io/paper-template/

```bash
# Use this repository as a template on GitHub ("Use this template" → new repo), then:
Rscript R/00_setup_packages.R                                  # install dependencies
cp configs/_template.yml configs/my_paper.yml                  # describe your paper
quarto render paper_template.qmd -P config:configs/my_paper.yml # render the analysis
```

## What is wired in

| § | Module | Config toggle | Implementation |
|---|--------|---------------|----------------|
| 1 | Sample construction + flow table | always | wave/age filters from `sample:` |
| 2 | Survey-weighted Table 1 | `table1` | `gtsummary::tbl_svysummary` |
| 3 | Weighted prevalence (overall, exposure, wave, region, age) | `prevalence_map` | `wprev()` on `srvyr` design |
| 4 | Prevalence ratios | `poisson_PR` | survey-weighted quasi-Poisson, robust SE |
| 5 | IPTW + SMD balance | `iptw` | DuGoff (2014) combined survey × propensity weights |
| 6 | Latent class analysis | `lca` | `poLCA`, BIC sweep K=2–5, entropy, class probabilities |
| 7 | Network analysis | `network` | EBIC-glasso via `bootnet`, correlation fallback |
| 8 | Inequality decomposition | `decomposition` | Oaxaca–Blinder–Fairlie for binary outcomes |
| 9 | Unmeasured confounding | `evalue` | E-values (VanderWeele & Ding 2017) |
| 10 | Clustering robustness | `ml_clustering` | k-means against the LCA solution |
| 11 | Run metadata | always | `sessionInfo()` + run RDS in `output/` |

Every optional package degrades gracefully: if `bootnet`, `poLCA`, `EValue`, or `gtsummary` are unavailable the document still renders with a documented fallback.

## Layout

```
paper_template.qmd        Parameterised analysis (11 modules, driven by -P config:)
R/helpers.R               Analysis library: design, estimators, IPTW, LCA, network, decomposition, E-values
R/00_setup_packages.R     Dependency installer
configs/_template.yml     Commented blank config — copy this per paper
configs/nph_triad.yml     Worked example: NPH-phenotype triad (LCA + network + decomposition)
configs/cancer_frailty.yml Worked example: cancer-survivor frailty (IPTW + diagnostics)
manuscript/               Manuscript skeleton, methods boilerplate, STROBE checklist, cover letter
preregistration/          OSF pre-analysis plan template
data/                     Analytic files live here and are never committed
scripts/                  new_paper.sh scaffolder, config validator
docs/                     Source of the coauthor guide site
output/, figures/         Render artefacts (git-ignored)
```

## Per-paper workflow

1. `scripts/new_paper.sh my_paper` — creates `configs/my_paper.yml` and `manuscript/my_paper/`.
2. Edit the config: sample, outcome, exposures, module toggles, method settings.
3. `python3 scripts/validate_configs.py` — catches missing settings blocks before a long render.
4. `make paper CONFIG=configs/my_paper.yml` — renders to `output/my_paper.html`.
5. Move numbers into `manuscript/my_paper/manuscript.qmd`; the methods boilerplate already describes the exact estimators the template ran.
6. `./smoke_test.sh` before handing the repo to a coauthor — renders every config and verifies portability.

## Data policy

No participant-level data is committed to this repository, and no synthetic stand-in is provided. Point the template at a real analytic file you are authorised to use (`data/` or `PAPER_DATA=/path/to/file`). `data/elsi_master_codebook.csv` documents the ELSI-Brasil harmonised backbone the example configs assume.

## Citation and license

Code is MIT-licensed (see `LICENSE`). Cite the repository via `CITATION.cff`. Methods citations for each module are listed in `manuscript/methods-boilerplate.md`.
