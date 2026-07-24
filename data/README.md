# data/

**Nothing in this folder is version-controlled** except this README and the codebook. Participant-level files stay local, under whatever data use agreement governs them.

## Expected input

One harmonised analytic file, one row per respondent-wave, in `.parquet` (preferred), `.csv`, or `.dta`. The template resolves the path in this order:

1. `PAPER_DATA` environment variable
2. `sample.data_file` in the active config (default `data/elsi_master.parquet`)

```bash
export PAPER_DATA=~/secure/elsi/elsi_master.parquet
quarto render paper_template.qmd -P config:configs/nph_triad.yml
```

## Required columns

| Column | Role |
|--------|------|
| `wave` | Wave indicator used for pooling and wave-stratified estimates |
| `psu` | Primary sampling unit |
| `stratum` | Sampling stratum |
| `w_pooled` (or the weight named in `sample.survey_weight`) | Survey weight, rescaled across pooled waves |
| `age`, `age_cat`, `female`, `race_label`, `nonwhite`, `educ_cat`, `educ_years`, `income_pc`, `income_pc_tercile`, `region_label`, `urban` | Standard covariate block used by Table 1, the adjustment set, and decomposition |

Plus every outcome, exposure, LCA indicator, and network variable named in your config. Run `python3 scripts/validate_configs.py` first, then check names against `elsi_master_codebook.csv`.

## ELSI-Brasil backbone

`elsi_master_codebook.csv` documents the harmonised ELSI Waves 1–3 master file (pooled cross-sections; 30,134 respondent-waves, 214 variables) the two example configs were written against. ELSI-Brasil public files must be obtained from the study's own distribution channel — they are not redistributed here.
