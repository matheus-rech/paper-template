# Working in this repository

## Ground rules

1. **No data in git.** Participant-level files stay under `data/` (ignored) or outside the repo via `PAPER_DATA`. Never commit a `.parquet`, `.dta`, or `.rds` extract.
2. **No numbers by hand.** Every estimate in the manuscript comes from a render of `paper_template.qmd`. Record the config path and render date in the manuscript header comment.
3. **One config per paper.** Do not edit `paper_template.qmd` for paper-specific choices — that is what `configs/*.yml` is for. If a paper genuinely needs new machinery, add a function to `R/helpers.R` and a module toggle so every future paper inherits it.
4. **Validate before rendering.** `python3 scripts/validate_configs.py` catches missing settings blocks in a second instead of 20 minutes in.
5. **Register before analysing.** Copy `preregistration/osf-pre-analysis-plan.md`, fill it against the locked config, and register.

## Adding a paper

```bash
scripts/new_paper.sh stroke_rehab
# edit configs/stroke_rehab.yml
make paper CONFIG=configs/stroke_rehab.yml
```

## Adding a method

- Implement it in `R/helpers.R` with a graceful fallback when an optional package is absent (`.has("pkg")`).
- Add a numbered section in `paper_template.qmd` guarded by `if (isTRUE(cfg$modules$your_module))`.
- Register the toggle in `configs/_template.yml`, `KNOWN_MODULES`/`MODULE_SETTINGS` in `scripts/validate_configs.py`, and the module table in `README.md`.
- Add a boilerplate paragraph with citations to `manuscript/methods-boilerplate.md`.
- Document it in `docs/modules.qmd`.

## Before handing off

```bash
./smoke_test.sh          # renders every config
quarto render docs       # guide site builds
```

## Commits and review

Small commits, imperative subject lines (`add stroke-rehab config`). Open a pull request for anything touching `R/helpers.R` or `paper_template.qmd`, since those affect every paper in flight.
