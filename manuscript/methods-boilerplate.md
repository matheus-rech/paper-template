# Methods boilerplate

Paste the paragraphs for the modules you enabled into `manuscript.qmd` § Methods, then edit the bracketed placeholders. Each paragraph describes what the template actually executes, so the methods section and the code cannot drift.

## Survey design (always)

> Analyses accounted for the complex sampling design using Taylor-series linearisation, declaring primary sampling units (`psu`), strata (`stratum`), and the pooled analytic weight (`[WEIGHT]`), with single-PSU strata centred on the sample grand mean. Waves were pooled as independent cross-sections; a wave indicator was retained in all adjusted models.

## § 2 Table 1 (`table1`)

> Weighted characteristics were summarised as weighted means (SD) for continuous variables and unweighted counts with weighted percentages for categorical variables, stratified by [EXPOSURE], with missingness reported where present.

## § 3 Weighted prevalence (`prevalence_map`)

> Weighted prevalence with 95% confidence intervals was estimated overall and by [EXPOSURE], wave, macro-region, and age group.

## § 4 Prevalence ratios (`poisson_PR`)

> Prevalence ratios were estimated with survey-weighted Poisson regression with a robust (sandwich) variance estimator, which yields consistent estimates of the prevalence ratio for binary outcomes without the convergence problems of log-binomial models [@zou2004]. Models were adjusted for [COVARIATES].

## § 5 IPTW (`iptw`)

> Because [EXPOSURE] is not randomly assigned, we estimated a propensity score for [TREATMENT] by logistic regression on [PS COVARIATES] and formed stabilised inverse-probability-of-treatment weights, multiplied by the survey weight following DuGoff et al. so that estimates remain generalisable to the target population [@dugoff2014]. Balance was assessed with standardised mean differences before and after weighting, with |SMD| < 0.10 taken as adequate. The primary model was then refit on the combined weights as a doubly-robust-style estimate.

## § 6 Latent class analysis (`lca`)

> Latent class models with [K RANGE] classes were fitted to [INDICATORS] using maximum likelihood [@linzer2011]. Model selection considered BIC, entropy, and class interpretability; the [K]-class solution is reported with class-conditional response probabilities and posterior class proportions.

## § 7 Network analysis (`network`)

> The conditional dependence structure among [VARIABLES] was estimated as a regularised partial-correlation network using graphical LASSO with EBIC model selection [@epskamp2018]. Near-collinear variables (|r| > 0.97) were dropped before estimation to guarantee a positive-definite input matrix; edge weights and node strength were assessed with 200 nonparametric bootstrap replicates. Where regularised estimation was not identifiable, the pairwise correlation matrix is reported instead and the network is interpreted descriptively.

## § 8 Decomposition (`decomposition`)

> The [GROUP] gap in [OUTCOME] was decomposed into an explained component attributable to differences in the distribution of [COVARIATES] and an unexplained residual component, using the Blinder-Oaxaca approach extended to binary outcomes [@fairlie2005]. Both pooled-coefficient and group-coefficient variants are reported.

## § 9 E-values (`evalue`)

> For each adjusted association we computed the E-value — the minimum strength of association that an unmeasured confounder would need with both exposure and outcome, conditional on measured covariates, to explain away the observed estimate — together with the E-value for the confidence limit closest to the null [@vanderweele2017].

## § 10 Clustering robustness (`ml_clustering`)

> As a model-free robustness check on the latent class solution, k-means clustering with the same number of groups was applied to the same indicators, and cluster sizes and centroids were compared with the latent class profiles.

## § 11 Reproducibility (always)

> The full analysis is a single parameterised Quarto document driven by a version-controlled YAML configuration [@paper_template]; the configuration file, R session information, and analytic sample size are archived with each render.
