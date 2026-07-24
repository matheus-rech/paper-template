# Pre-analysis plan

Register this before running the analysis. Everything here maps onto keys in the paper config, so the registration and the executed code stay aligned.

## 1. Title and authors

## 2. Research question and estimand

State the target quantity in words (e.g. "population prevalence ratio of OUTCOME comparing EXPOSURE levels, in adults aged ≥ AGE_MIN, pooled over waves W"). Note explicitly that the design is repeated cross-sectional and the estimand is descriptive/associational unless a target-trial framing is being made.

## 3. Hypotheses

H1 … H2 … Directional where justified; label anything exploratory as exploratory.

## 4. Data source

Survey, waves, access date, version of the harmonised master file, and the data use agreement under which it is held. Confirm that data were already collected and, if applicable, that the analyst has not yet seen outcome-exposure associations.

## 5. Sample

- `sample.include_waves`:
- `sample.age_min`:
- Exclusions, in order:
- Expected analytic n:

## 6. Variables

| Role | Config key | Variable | Operationalisation |
|------|-----------|----------|--------------------|
| Outcome | `outcomes.primary` | | |
| Sensitivity outcome | `outcomes.sensitivity` | | |
| Exposure | `exposures.primary` | | |
| Adjustment set | `exposures.secondary` | | |

## 7. Analysis plan

Enabled modules and their prespecified settings:

- [ ] `table1`
- [ ] `poisson_PR` — adjustment set as above; PR with robust SE
- [ ] `iptw` — treatment, PS covariates, stabilised weights, balance threshold |SMD| < 0.10
- [ ] `lca` — indicators, K range, selection rule (BIC + entropy), primary K
- [ ] `network` — variables, EBIC-glasso, 200 bootstraps
- [ ] `decomposition` — group variable and covariates
- [ ] `evalue`
- [ ] `ml_clustering`

Survey design: PSU `psu`, strata `stratum`, weight `sample.survey_weight`, lonely PSU adjustment.

## 8. Missing data

Mechanism assumed, `na_drop` setting, imputation model and number of imputations if used, and the complete-case comparison.

## 9. Sensitivity and robustness

Age restriction, alternative outcome definitions, wave-stratified estimates, E-values, unweighted comparison.

## 10. Inference criteria

Alpha, multiplicity handling, and what counts as support for each hypothesis.

## 11. Deviations

Any change after registration is recorded here with its date and rationale, and reported in the manuscript.
