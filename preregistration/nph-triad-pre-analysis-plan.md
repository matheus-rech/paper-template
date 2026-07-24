# Pre-analysis plan — NPH-phenotype triad in older Brazilian adults

**Registration type:** locked analysis plan for an already-collected, publicly distributed survey, with prior-exposure disclosure (§ 12).
**Status:** draft for OSF submission — complete the bracketed items in § 1, § 4, and § 13 before registering.

| Field | Value |
|-------|-------|
| Analysis repository | https://github.com/matheus-rech/paper-template |
| Locked config | `configs/nph_triad.yml` |
| Locked commit | `77daba1977840efd9e201c1058ebd19679244848` (2026-07-24) |
| Executable artefact | `paper_template.qmd`, rendered as `quarto render paper_template.qmd -P config:configs/nph_triad.yml` |
| Target journal | Lancet Regional Health – Americas |

Every element of this plan corresponds to a key in the locked config, so the registration can be checked line-by-line against the code that runs. Any later change to the config is a deviation and is logged in § 13.

---

## 1. Title and authors

**Working title.** Prevalence and correlates of the normal-pressure-hydrocephalus phenotype in older Brazilian adults: a pooled cross-sectional analysis of ELSI-Brazil 2015–2024

**Short title.** NPH-phenotype triad in older Brazilian adults

**Authors.** Matheus Machado Rech (Harvard T.H. Chan School of Public Health) — corresponding; coauthors to be confirmed before registration [COMPLETE].

**Contributions.** MMR: conception, harmonisation, analysis, drafting. [Remaining CRediT roles to be assigned.]

---

## 2. Research question and estimand

**Question.** How common is the clinical triad of gait disturbance, cognitive impairment, and urinary incontinence — the normal-pressure-hydrocephalus (NPH) phenotype — among community-dwelling Brazilians aged 60 years and older, and how does it vary across age, sex, region, urbanicity, race, education, and income?

**Estimands.**

1. **Primary (descriptive).** The population prevalence of the NPH-phenotype triad in Brazilians aged ≥ 60, pooled over the three ELSI-Brasil waves, with 95% confidence intervals reflecting the complex sampling design.
2. **Secondary (associational).** Adjusted prevalence ratios for the triad across levels of age category and each sociodemographic covariate, conditional on the adjustment set in § 6.
3. **Secondary (structural).** Whether gait, cognitive, and urinary symptoms organise into discrete latent phenotypic classes, and the partial-correlation structure among the component symptoms.
4. **Secondary (distributional).** The share of the racial gap in triad prevalence attributable to differences in the distribution of measured socioeconomic and demographic characteristics versus a residual unexplained component.

**Design and inferential stance.** ELSI-Brasil waves are treated as **three independent pooled cross-sections**, not a closed cohort; no individual linkage is used. All estimates are prevalence-based and associational. No causal claim is made about any covariate; E-values (§ 7) are reported to quantify how fragile the adjusted associations are to unmeasured confounding, not to license causal language.

**What this study cannot do.** ELSI-Brasil contains no neuroimaging and no CSF tap-test response, so idiopathic NPH cannot be diagnosed. The outcome is explicitly a **clinical-syndrome phenotype**, an epidemiological proxy used by prior community prevalence studies, which reported 1.3% in Norwegians aged 70+ ([Klassen & Ahlskog, Neurology 2011](https://doi.org/10.1212/WNL.0b013e31820d70be)) and 2.9% in Japanese adults aged 70+ ([Hiraoka et al., J Neurosurg 2008](https://doi.org/10.3171/jns/2008/109/12/1003)). This framing is stated in the title, abstract, and every results table.

---

## 3. Hypotheses

| ID | Hypothesis | Direction | Status |
|----|-----------|-----------|--------|
| H1 | The weighted prevalence of the NPH-phenotype triad in adults aged ≥ 60 falls within the range reported by community-based studies (approximately 1–4%). | Bounded prediction | Confirmatory |
| H2 | Triad prevalence increases monotonically across age categories. | Positive gradient in `age_cat` | Confirmatory |
| H3 | Triad prevalence is higher in respondents with lower education and in the lowest income tercile, after adjustment. | Inverse SES gradient | Confirmatory |
| H4 | Triad prevalence is higher in the North and Northeast macro-regions and in rural areas than in the urban Southeast. | Regional and urbanicity gradient | Confirmatory |
| H5 | A latent class solution separates a robust class, a gait–cognitive class, a urological-dominant class, and a full-triad class. | Four interpretable classes | Confirmatory-descriptive |
| H6 | Gait and cognitive indicators are more strongly conditionally associated with each other than either is with urinary incontinence. | Network edge ordering | Exploratory |
| H7 | The racial gap in triad prevalence is predominantly explained by the measured socioeconomic composition rather than by an unexplained residual. | Explained > unexplained | Exploratory |

Sex differences, wave differences, and all dyad-level results are **exploratory** and will be reported as such. Wave contrasts in particular are not interpreted as temporal trends, because the design is repeated cross-sectional and instrument wording changed between baseline and later waves (§ 10).

---

## 4. Data source

| Item | Value |
|------|-------|
| Study | ELSI-Brasil (Brazilian Longitudinal Study of Aging), public-use files |
| Waves | Baseline (2015–16), Wave 2 (2019–21), Wave 3 (2023–24) |
| Analytic file | Harmonised master file, one row per respondent-wave: 30,134 rows, 214 variables |
| Access | Public distribution channel of the ELSI-Brasil study [record access date and file version before registering] |
| Ethics | Secondary analysis of de-identified public-use data; source-study approval and consent documented by the ELSI-Brasil investigators. [Confirm whether a local IRB exemption determination is required by Harvard Chan and record the determination number.] |
| Redistribution | Participant-level data are not redistributed in the analysis repository; only code, configuration, and the codebook are public. |

**Harmonisation already performed and locked.** Missing-value codes (8/88/888, 9/99/999) were stripped from `recall_words`, `verbal_fluency`, `meds_count`, and out-of-pocket amounts; cognition z-scores were computed wave-internally and residualised on age × sex × education; weights were rescaled and verified to sum to the wave-specific national population totals. The harmonisation script is version-controlled and is not modified after registration.

---

## 5. Sample

| Config key | Value |
|-----------|-------|
| `sample.include_waves` | `[1, 2, 3]` — all three waves pooled |
| `sample.age_min` | `60` |
| `sample.sensitivity_age_min` | `70` |
| `sample.survey_weight` | `w_pooled` |
| `sample.na_drop` | `false` |

**Exclusion cascade** (reported as the § 1 flow table in every render):

1. All respondent-waves in the harmonised master file: 30,134.
2. Restricted to waves 1–3: no exclusions by construction.
3. Restricted to age ≥ 60.

**Expected analytic n ≈ 20,900** respondent-waves. The pilot render (§ 12) produced n = 20,932; the registered analysis uses whatever the locked config yields on the locked master file, and any discrepancy is reported.

**No further exclusions** are applied in the primary analysis. Institutionalised respondents are already out of frame by ELSI's community-dwelling design.

---

## 6. Variables

### Outcome

| Role | Config key | Variable | Definition |
|------|-----------|----------|------------|
| Primary | `outcomes.primary` | `nph_triad` | Co-occurrence of all three: composite gait disturbance, cognitive impairment (composite cognition z < −1 SD), and urine-positive incontinence |
| Sensitivity | `outcomes.sensitivity` | `nph_triad_strict` | Strict gait (walking-100 m difficulty or device use only) + cognition z < −1.5 SD + urine-positive incontinence |
| Components | `outcomes.components` | `nph_gait`, `cog_impair`, `nph_ui` | Reported individually in Table 1 and in prevalence tables |
| Dyads (exploratory) | `outcomes.dyads` | `dyad_gait_cog`, `dyad_gait_ui`, `dyad_cog_ui` | Two-way combinations, for the symptom-ladder description |

Component operationalisations, locked:

- **Gait disturbance** (`nph_gait`) — any of: difficulty walking 100 m, use of a walking device, or ≥ 1 fall in the past 12 months. Strict variant drops the fall criterion.
- **Cognitive impairment** (`cog_impair`) — composite z-score of 10-word immediate recall and one-minute animal verbal fluency, computed within wave and residualised on age, sex, and education, thresholded at < −1 SD. Sensitivity threshold < −1.5 SD (`cog_impair_15sd`).
- **Urinary incontinence** (`nph_ui`) — urine-positive responses only, isolating urinary from faecal incontinence using the value-label set.

### Exposures and adjustment set

| Role | Config key | Variables |
|------|-----------|-----------|
| Primary exposure | `exposures.primary` | `age_cat` |
| Adjustment set | `exposures.secondary` | `female`, `region_label`, `urban`, `nonwhite`, `educ_cat`, `income_pc_tercile`, `wave` |

The regression model is exactly `nph_triad ~ age_cat + female + region_label + urban + nonwhite + educ_cat + income_pc_tercile + wave`. `age_cat` is the headline exposure because the age gradient is the primary biological claim; every other term is both a covariate and a reported correlate. No interactions are prespecified; any interaction explored later is labelled post hoc.

### Design variables

`psu` (primary sampling unit), `stratum` (sampling stratum), `w_pooled` (pooled analytic weight).

---

## 7. Analysis plan

All analyses run from the locked config. Modules set to `false` will not be run and will not be reported.

| Module | Setting | What it executes |
|--------|---------|------------------|
| `table1` | true | Survey-weighted Table 1 stratified by `age_cat`, with an overall column: weighted mean (SD) for continuous, unweighted n with weighted % for categorical, missingness shown where present |
| `prevalence_map` | true | Weighted prevalence with 95% CI by macro-region and age group, in addition to the always-run overall, by-exposure, and by-wave estimates |
| `poisson_PR` | true | Survey-weighted quasi-Poisson regression with robust (sandwich) SEs, reported as prevalence ratios with 95% CI |
| `iptw` | **false** | Not applicable: this is descriptive epidemiology with no treatment contrast. Registered as deliberately off so that no reader expects, and no analyst adds, a propensity-score layer post hoc |
| `iptw_diagnostics` | false | — |
| `lca` | true | See settings below |
| `network` | true | See settings below |
| `decomposition` | true | See settings below |
| `evalue` | true | E-value for each non-intercept PR term and for the confidence limit nearest the null |
| `ml_clustering` | true | k-means with K = 4 on the LCA indicators, as a model-free robustness check |
| `mediation` | false | Not wired; no mediation claim is made |

**Survey design.** Taylor-series linearisation with `ids = psu`, `strata = stratum`, `weights = w_pooled`, `nest = TRUE`, and `survey.lonely.psu = "adjust"` (single-PSU strata centred on the sample grand mean). `wave` is retained in all adjusted models.

**Latent class analysis** (`lca_settings`, locked):

- Indicators: `nph_gait`, `cog_impair`, `nph_ui`, `fall_12mo` (binary, shifted 0/1 → 1/2 for estimation).
- Classes tried: K = 2, 3, 4, 5. **Primary solution: K = 4.**
- Selection evidence reported: BIC across the sweep, entropy, class-conditional response probabilities, posterior class proportions.
- **Decision rule.** K = 4 is the registered primary solution because it is the substantively hypothesised structure (H5). If BIC prefers a different K, both are reported: K = 4 as the registered primary and the BIC-preferred solution as a sensitivity analysis. Entropy < 0.80 or a class smaller than 2% of the weighted sample is reported as poor separation and interpreted cautiously rather than suppressed.

**Network analysis** (`network_settings`, locked):

- Variables: `gait_walk100_diff`, `gait_device`, `gait_fall`, `recall_z`, `fluency_z`, `nph_ui`, `fr_exhaust`.
- Regularised partial-correlation network (graphical LASSO with EBIC model selection). Variables with |r| > 0.97 are dropped before estimation to guarantee a positive-definite input; composite scores are therefore excluded by construction.
- Edge and node-strength stability from 200 nonparametric bootstrap replicates.
- If regularised estimation is not identifiable, the pairwise correlation matrix is reported instead and the structure is described, not modelled.
- The network is estimated **unweighted** with respect to the survey design; it is presented as a descriptive dependence structure only, never as a causal graph.

**Decomposition** (`decomposition_settings`, locked):

- Group variable: `nonwhite`. Covariates: `age`, `female`, `educ_years`, `income_pc`, `urban`.
- Blinder–Oaxaca decomposition extended to binary outcomes (Fairlie), reporting both pooled-coefficient and group-coefficient variants, split into explained and unexplained components.

**E-values.** Computed on the RR scale for every non-intercept term of the primary PR model, with the E-value for the confidence limit closest to the null. Interpretation is benchmarked against the strongest measured association in the same model.

---

## 8. Missing data

`sample.na_drop: false` — missing values are retained rather than dropped at the sample-construction step.

| Variable | Missing in master file |
|----------|-----------------------|
| `nph_triad` | 1.53% |
| `nph_gait` | 0.14% |
| `nph_ui` | 0% |
| `cog_impair` | 9.53% |

**Primary analysis** is complete-case with respect to the model terms, given the low outcome missingness. Complete-case n is reported alongside the analytic n.

**Registered sensitivity analysis.** Because cognition drives outcome missingness at nearly 10%, missingness is assumed to be at random conditional on age, sex, education, region, and wave, and the primary prevalence and PR estimates are re-estimated under multiple imputation by chained equations (m = 20, imputation model containing all analysis variables plus design variables, estimates combined by Rubin's rules). Agreement between complete-case and imputed estimates is reported; disagreement is discussed as a limitation rather than resolved by preference.

**Missingness pattern reporting.** A comparison of respondents with and without a computable cognition score, on the § 6 covariates, is reported so readers can judge the MAR assumption.

---

## 9. Sensitivity and robustness analyses

Registered, in this order:

1. **Age restriction** — repeat the primary prevalence and PR analyses in adults aged ≥ 70 (`sensitivity_age_min: 70`), the age band most comparable to the Norwegian and Japanese community estimates.
2. **Strict outcome** — repeat with `nph_triad_strict` (strict gait, cognition < −1.5 SD).
3. **Cognitive threshold** — repeat with the −1.5 SD cognition indicator alone, holding gait and UI definitions fixed.
4. **Wave-stratified estimates** — report prevalence separately by wave with an explicit statement that the design does not support trend inference and that baseline gait-item wording differs from later waves.
5. **Multiple imputation** — as specified in § 8.
6. **Unweighted comparison** — report the unweighted triad prevalence beside the weighted estimate to make the weighting contribution visible.
7. **E-values** — for every adjusted association in the primary model.
8. **Clustering agreement** — k-means (K = 4) versus the four-class LCA solution, reporting cluster sizes and centroids.
9. **Component ladder** — prevalence of each single component and each dyad, to show where the triad sits in the symptom cascade.

Analyses considered but **not registered**, and therefore explicitly labelled post hoc if performed later: exclusion of diuretic users, exclusion of women with prior gynaecological surgery, exclusion of wheelchair users, UI severity thresholds, restriction to the harmonised common core, national burden projection against IBGE population counts, and bootstrap CIs for the latent class solution. These require variables or external data outside the locked config.

---

## 10. Inference criteria

- Two-sided 95% confidence intervals throughout; α = 0.05 where a test is reported.
- **Primary emphasis is on estimation, not testing.** Interval width and direction are reported; results are not dichotomised as significant or not.
- **No multiplicity correction is applied**, because the confirmatory claims are a small prespecified set (H1–H5) and the remaining outputs are explicitly descriptive or exploratory. Every exploratory result is labelled as such in text and tables, so the reader can discount accordingly.
- **Support for each hypothesis.** H1: the weighted triad prevalence point estimate and its CI fall within 1–4%. H2: monotone increase in adjusted PRs across `age_cat` with the top category's CI excluding 1. H3, H4: adjusted PRs in the hypothesised direction with CIs excluding 1. H5: a four-class solution with entropy ≥ 0.80, interpretable class profiles, and no class below 2% of the weighted sample. H6, H7: descriptive comparison only, no threshold.
- **Language rule.** No causal verbs for any covariate–outcome association. Wave contrasts are never described as trends, changes, or increases over time.

---

## 11. Reporting and reproducibility

- Reported per STROBE for cross-sectional studies, using the checklist in `manuscript/STROBE-checklist.md`.
- Methods text is generated from `manuscript/methods-boilerplate.md`, which describes exactly what the enabled modules compute, so the methods section cannot drift from the code.
- Each render archives the config, the analytic n, and `sessionInfo()` to `output/nph_triad_run.rds`. The manuscript cites the commit hash of the render that produced the reported numbers.
- The full analysis is one parameterised Quarto document plus one YAML config, both public at the repository above; coauthor documentation is at https://matheus-rech.github.io/paper-template/.
- Deviations are logged in § 13 and reported in the manuscript, not silently absorbed.

---

## 12. Prior exposure to the data (disclosure)

This registration is **not analyst-blind**, and the plan should be read accordingly.

1. The harmonised master file was built and validated by the lead author, which required inspecting distributions, missingness, and weight totals for all analysis variables.
2. A **coarse pilot operationalisation** of the triad was computed before the components were harmonised across waves, yielding weighted prevalence in adults aged 60+ of 3.3% (baseline), 2.0% (Wave 2), and 1.8% (Wave 3), with the pre-harmonisation baseline gait item known to be coded differently from later waves. These figures informed H1 and confirmed biological plausibility against the published Norwegian and Japanese estimates.
3. A **full pilot render** of the locked template on the harmonised file was executed on 2026-06-26, producing all eleven modules on n = 20,932 for the purpose of verifying that the code executes and the operationalisations behave sensibly.

**What follows from this.** H1 is a bounded, literature-anchored prediction that was partly informed by the pilot, and is labelled confirmatory-with-disclosure rather than blind. H2–H4 follow from prior literature on ageing and health inequality in Brazil, not from the pilot. H5 was specified from the clinical NPH phenotype hypothesis before any latent class model was fitted. The value of this registration is therefore **specification lock-in** — the sample, outcome definitions, adjustment set, module stack, LCA class count, network variable list, decomposition covariates, missing-data strategy, and sensitivity list are fixed at commit `77daba1` and cannot be tuned after seeing final estimates — rather than a claim of naivety about the data.

---

## 13. Deviations from this plan

Log every change with its date, the config commit before and after, and the rationale. Deviations are reported in the manuscript's Methods or a supplementary appendix.

| Date | Change | Commit before → after | Rationale |
|------|--------|----------------------|-----------|
| | | | |

---

## Appendix — locked config

`configs/nph_triad.yml` at commit `77daba1977840efd9e201c1058ebd19679244848`:

```yaml
sample:
  data_file: "data/elsi_master.parquet"
  age_min: 60
  sensitivity_age_min: 70
  include_waves: [1, 2, 3]
  survey_weight: "w_pooled"
  na_drop: false

outcomes:
  primary: "nph_triad"
  sensitivity: ["nph_triad_strict"]
  dyads: ["dyad_gait_cog", "dyad_gait_ui", "dyad_cog_ui"]
  components: ["nph_gait", "cog_impair", "nph_ui"]

exposures:
  primary: "age_cat"
  secondary: ["female", "region_label", "urban", "nonwhite", "educ_cat",
              "income_pc_tercile", "wave"]

modules:
  table1: true
  prevalence_map: true
  poisson_PR: true
  iptw: false
  lca: true
  network: true
  decomposition: true
  mediation: false
  evalue: true
  ml_clustering: true
  iptw_diagnostics: false

lca_settings:
  indicators: ["nph_gait", "cog_impair", "nph_ui", "fall_12mo"]
  classes_to_try: [2, 3, 4, 5]
  primary_classes: 4

network_settings:
  variables: ["gait_walk100_diff", "gait_device", "gait_fall", "recall_z",
              "fluency_z", "nph_ui", "fr_exhaust"]

decomposition_settings:
  group_var: "nonwhite"
  covariates: ["age", "female", "educ_years", "income_pc", "urban"]
```

## Methods references

- Zou G. A modified Poisson regression approach to prospective studies with binary data. Am J Epidemiol 2004. https://doi.org/10.1093/aje/kwh090
- Linzer DA, Lewis JB. poLCA: an R package for polytomous variable latent class analysis. J Stat Softw 2011. https://doi.org/10.18637/jss.v042.i10
- Epskamp S, Fried EI. A tutorial on regularized partial correlation networks. Psychol Methods 2018. https://doi.org/10.1037/met0000167
- Fairlie RW. An extension of the Blinder-Oaxaca decomposition technique to logit and probit models. J Econ Soc Meas 2005. https://doi.org/10.3233/JEM-2005-0259
- VanderWeele TJ, Ding P. Sensitivity analysis in observational research: introducing the E-value. Ann Intern Med 2017. https://doi.org/10.7326/M16-2607
- von Elm E, et al. The STROBE statement. Ann Intern Med 2007. https://doi.org/10.7326/0003-4819-147-8-200710160-00010
- Klassen BT, Ahlskog JE. Normal pressure hydrocephalus: how often does the diagnosis hold water? Neurology 2011. https://doi.org/10.1212/WNL.0b013e31820d70be
- Hiraoka K, et al. Prevalence of idiopathic normal-pressure hydrocephalus in the elderly population of a Japanese rural community. J Neurosurg 2008. https://doi.org/10.3171/jns/2008/109/12/1003
