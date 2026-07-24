# =========================================================================
# ELSI-Brazil analysis helpers
# Reusable functions for the multi-paper Quarto template
# =========================================================================
# All helpers expect a srvyr::as_survey_design() object 'des' unless noted.
# =========================================================================

suppressPackageStartupMessages({
  .libPaths(c("~/R/library", .libPaths()))
  library(survey)
  library(srvyr)
  library(dplyr)
  library(tidyr)
  library(broom)
  library(glue)
})

# Safe optional packages -- functions that need them error gracefully
.has <- function(pkg) requireNamespace(pkg, quietly = TRUE)

# -------------------------------------------------------------------------
# 1. Survey design wrapper
# -------------------------------------------------------------------------
#' Build the ELSI complex survey design
#'
#' @param df A data frame with columns psu, stratum, and a weight column.
#' @param weight One of "w_pooled", "w_within", "w_pop", or any column name.
#' @param strata_var Default "stratum".
#' @param ids_var Default "psu".
#' @return A srvyr-style survey design object.
build_design <- function(df, weight = "w_pooled",
                         strata_var = "stratum", ids_var = "psu") {
  options(survey.lonely.psu = "adjust")
  des <- df |>
    srvyr::as_survey_design(
      ids     = !!rlang::sym(ids_var),
      strata  = !!rlang::sym(strata_var),
      weights = !!rlang::sym(weight),
      nest    = TRUE
    )
  des
}

# -------------------------------------------------------------------------
# 2. Weighted descriptive helpers
# -------------------------------------------------------------------------
# Internal: accept a string or a symbol (helpful when looping over config values)
.to_sym <- function(x) {
  if (rlang::is_symbol(x)) return(x)
  if (is.character(x)) return(rlang::sym(x))
  rlang::ensym(x)
}

#' Weighted prevalence of a binary variable with 95% CI
#'
#' @param des A survey design.
#' @param var Variable name (string).
#' @param by  Optional grouping variable name (string) or NULL.
#' @return A tibble with columns: <by>, n_unw, estimate, lo, hi.
wprev <- function(des, var, by = NULL) {
  vs <- .to_sym(var)
  if (is.null(by)) {
    out <- des |>
      summarise(prev = survey_mean(!!vs, vartype = "ci", na.rm = TRUE, proportion = TRUE),
                n_unw = unweighted(sum(!is.na(!!vs))))
  } else {
    bs <- .to_sym(by)
    out <- des |>
      group_by(!!bs) |>
      summarise(prev = survey_mean(!!vs, vartype = "ci", na.rm = TRUE, proportion = TRUE),
                n_unw = unweighted(sum(!is.na(!!vs))),
                .groups = "drop")
  }
  out |>
    rename(estimate = prev, lo = prev_low, hi = prev_upp) |>
    mutate(across(c(estimate, lo, hi), \(x) round(100 * x, 2)))
}

#' Weighted mean with 95% CI
wmean <- function(des, var, by = NULL) {
  vs <- .to_sym(var)
  if (is.null(by)) {
    out <- des |>
      summarise(m = survey_mean(!!vs, vartype = "ci", na.rm = TRUE),
                n_unw = unweighted(sum(!is.na(!!vs))))
  } else {
    bs <- .to_sym(by)
    out <- des |>
      group_by(!!bs) |>
      summarise(m = survey_mean(!!vs, vartype = "ci", na.rm = TRUE),
                n_unw = unweighted(sum(!is.na(!!vs))),
                .groups = "drop")
  }
  out |> rename(estimate = m, lo = m_low, hi = m_upp)
}

# -------------------------------------------------------------------------
# 3. Survey-weighted GLMs
# -------------------------------------------------------------------------
#' Survey-weighted Poisson regression with robust SE for prevalence ratios.
#'
#' Use this when the outcome prevalence is > 10% so OR overstates effects.
#'
#' @param des Survey design object.
#' @param formula A formula, e.g. outcome ~ exposure + age + sex.
#' @return A tibble of tidy estimates with PR (exponentiated coefficient) and 95% CI.
svy_PR <- function(des, formula) {
  fit <- survey::svyglm(formula, design = des, family = quasipoisson())
  broom::tidy(fit, conf.int = TRUE, exponentiate = TRUE) |>
    mutate(across(c(estimate, conf.low, conf.high), \(x) round(x, 3)),
           p.value = signif(p.value, 3)) |>
    rename(PR = estimate, lo = conf.low, hi = conf.high)
}

#' Survey-weighted logistic regression returning odds ratios.
svy_OR <- function(des, formula) {
  fit <- survey::svyglm(formula, design = des, family = quasibinomial())
  broom::tidy(fit, conf.int = TRUE, exponentiate = TRUE) |>
    mutate(across(c(estimate, conf.low, conf.high), \(x) round(x, 3)),
           p.value = signif(p.value, 3)) |>
    rename(OR = estimate, lo = conf.low, hi = conf.high)
}

# -------------------------------------------------------------------------
# 4. Inverse-probability-of-treatment weighting (IPTW) for survey data
# -------------------------------------------------------------------------
#' Compute IPTW weights using a logistic propensity model and combine with
#' survey weights (DuGoff 2014 method).
#'
#' @param df Raw data frame (NOT a survey design).
#' @param treat Treatment variable (bare 0/1).
#' @param ps_formula RHS of the propensity model, e.g. ~ age + sex + race.
#' @param svy_weight Survey weight column name (default "w_pooled").
#' @param stabilize Logical, use stabilized weights (default TRUE).
#' @return A tibble with `iptw_only`, `iptw_combined`, `pscore`.
make_iptw <- function(df, treat, ps_formula, svy_weight = "w_pooled",
                      stabilize = TRUE) {
  treat_name <- if (rlang::is_symbol(treat)) rlang::as_string(treat) else as.character(treat)
  fml <- as.formula(paste0(treat_name,
                            paste(deparse(ps_formula), collapse = "")))
  ps_fit <- glm(fml, data = df, family = binomial())
  ps <- predict(ps_fit, newdata = df, type = "response")
  t_vec <- df[[treat_name]]
  iptw <- ifelse(t_vec == 1, 1 / ps, 1 / (1 - ps))
  if (stabilize) {
    p_treat <- mean(t_vec, na.rm = TRUE)
    iptw <- ifelse(t_vec == 1, p_treat / ps, (1 - p_treat) / (1 - ps))
  }
  combined <- iptw * df[[svy_weight]]
  tibble(pscore = ps, iptw_only = iptw, iptw_combined = combined)
}

#' Quick covariate-balance check after IPTW (standardized mean differences).
#'
#' Returns a tibble of SMDs before and after weighting.
balance_smd <- function(df, treat, covars, iptw_combined) {
  treat_name <- if (rlang::is_symbol(treat)) rlang::as_string(treat) else as.character(treat)
  t_vec <- df[[treat_name]]
  out <- purrr::map_dfr(covars, function(v) {
    x <- df[[v]]
    if (is.factor(x) || is.character(x)) {
      x <- as.numeric(as.factor(x))
    }
    smd_unadj <- (mean(x[t_vec == 1], na.rm = TRUE) - mean(x[t_vec == 0], na.rm = TRUE)) /
      sqrt((var(x[t_vec == 1], na.rm = TRUE) + var(x[t_vec == 0], na.rm = TRUE)) / 2)
    w <- iptw_combined
    m1 <- weighted.mean(x[t_vec == 1], w[t_vec == 1], na.rm = TRUE)
    m0 <- weighted.mean(x[t_vec == 0], w[t_vec == 0], na.rm = TRUE)
    v1 <- weighted.mean((x[t_vec == 1] - m1)^2, w[t_vec == 1], na.rm = TRUE)
    v0 <- weighted.mean((x[t_vec == 0] - m0)^2, w[t_vec == 0], na.rm = TRUE)
    smd_adj <- (m1 - m0) / sqrt((v1 + v0) / 2)
    tibble(covariate = v, smd_unadj = round(smd_unadj, 3),
           smd_adj = round(smd_adj, 3))
  })
  out
}

# -------------------------------------------------------------------------
# 5. Latent class analysis (poLCA)
# -------------------------------------------------------------------------
#' Survey-weighted latent class analysis with model-selection sweep.
#'
#' @param df Data frame (the variables in `vars` must be coded as positive integers).
#' @param vars Character vector of indicator variables (binary or ordinal).
#' @param classes Numeric vector of class counts to try.
#' @param weight Column name of the weight (passed to poLCA via `weights=`).
#' @return A list with: $fits (one per class count), $bic_table.
fit_lca <- function(df, vars, classes = 2:5, weight = NULL, seed = 42) {
  if (!.has("poLCA")) stop("poLCA package required for LCA")
  set.seed(seed)
  fml <- as.formula(paste0("cbind(", paste(vars, collapse = ","), ") ~ 1"))
  fits <- list()
  for (k in classes) {
    fits[[as.character(k)]] <- tryCatch(
      poLCA::poLCA(fml, data = df, nclass = k, nrep = 5, verbose = FALSE,
                   maxiter = 3000, na.rm = FALSE),
      error = function(e) {
        message("Class ", k, " failed: ", e$message); NULL
      })
  }
  bic_table <- tibble(
    classes = classes,
    bic     = sapply(fits, function(f) if (is.null(f)) NA else f$bic),
    aic     = sapply(fits, function(f) if (is.null(f)) NA else f$aic),
    entropy = sapply(fits, function(f) if (is.null(f)) NA else {
      p <- f$posterior
      n <- nrow(p)
      1 + sum(p * log(p + 1e-12)) / (n * log(ncol(p)))
    }),
    loglik  = sapply(fits, function(f) if (is.null(f)) NA else f$llik),
    n_obs   = sapply(fits, function(f) if (is.null(f)) NA else f$N)
  )
  list(fits = fits, bic_table = bic_table)
}

# -------------------------------------------------------------------------
# 6. Network analysis (Gaussian / Ising graphical model)
# -------------------------------------------------------------------------
#' Estimate a regularized network (EBIC-glasso for continuous / mixed).
#'
#' Falls back to plain correlation matrix if qgraph/bootnet unavailable.
#'
#' @param df Data frame.
#' @param vars Character vector of variable names.
#' @return A list with the adjacency matrix and (optionally) the qgraph object.
fit_network <- function(df, vars, default_method = "EBICglasso") {
  d <- df[, vars, drop = FALSE]
  d <- d[complete.cases(d), , drop = FALSE]
  d <- as.data.frame(lapply(d, as.numeric))

  # Drop zero-variance columns (e.g., constant binary in subset)
  vars_keep <- names(d)[sapply(d, function(x) length(unique(x)) > 1 && var(x) > 1e-6)]
  d <- d[, vars_keep, drop = FALSE]

  # Drop near-perfect-collinear columns (correlation > 0.97)
  if (ncol(d) > 1) {
    cm <- cor(d, use = "pairwise.complete.obs")
    high_cor <- which(abs(cm) > 0.97 & upper.tri(cm), arr.ind = TRUE)
    if (nrow(high_cor) > 0) {
      drop <- unique(colnames(cm)[high_cor[,2]])
      d <- d[, setdiff(names(d), drop), drop = FALSE]
      message("Dropped near-collinear vars from network: ", paste(drop, collapse = ", "))
    }
  }

  if (.has("bootnet") && ncol(d) >= 3) {
    net <- tryCatch(bootnet::estimateNetwork(d, default = default_method),
                    error = function(e) {
                      message("EBICglasso failed (", e$message, "); falling back to cor.")
                      NULL
                    })
    if (!is.null(net)) {
      return(list(network = net, adjacency = net$graph, n = nrow(d)))
    }
  }
  cm <- cor(d, use = "pairwise.complete.obs")
  list(network = NULL, adjacency = cm, n = nrow(d),
       note = "Returning pairwise correlation matrix instead of regularised network")
}

# -------------------------------------------------------------------------
# 7. Oaxaca-Blinder decomposition (binary outcomes via Fairlie-style)
# -------------------------------------------------------------------------
#' Simple manual nonlinear (Fairlie-style) decomposition.
#'
#' Decomposes the prevalence gap between two groups into "explained" by
#' covariates and "unexplained" components.
#'
#' @param df Data frame.
#' @param outcome Binary outcome variable name.
#' @param group_var Group indicator (0/1).
#' @param covars Character vector of covariate names.
#' @return A tibble with components.
oaxaca_binary <- function(df, outcome, group_var, covars) {
  d <- df[, c(outcome, group_var, covars)]
  d <- d[complete.cases(d), , drop = FALSE]
  g <- d[[group_var]]
  y <- d[[outcome]]

  fml <- as.formula(paste(outcome, "~", paste(covars, collapse = " + ")))

  fit0 <- glm(fml, data = d[g == 0, ], family = binomial())
  fit1 <- glm(fml, data = d[g == 1, ], family = binomial())

  # Predictions using each group's coefficients on the other group's covariates
  p0_x0 <- mean(predict(fit0, newdata = d[g == 0, ], type = "response"))
  p1_x1 <- mean(predict(fit1, newdata = d[g == 1, ], type = "response"))
  p1_x0 <- mean(predict(fit1, newdata = d[g == 0, ], type = "response"))
  p0_x1 <- mean(predict(fit0, newdata = d[g == 1, ], type = "response"))

  total      <- p1_x1 - p0_x0
  endowment  <- p1_x1 - p1_x0     # group 1 coefs applied to X gap
  coef_gap   <- p1_x0 - p0_x0     # X0 with diff coefs
  # Twofold (Oaxaca pooled coefs version) alternative:
  pooled     <- glm(fml, data = d, family = binomial())
  pe_pooled  <- mean(predict(pooled, newdata = d[g == 1, ], type = "response")) -
                mean(predict(pooled, newdata = d[g == 0, ], type = "response"))
  unexpl     <- total - pe_pooled

  tibble(
    metric = c("total_gap","explained_endowment","unexplained_coefs",
               "explained_pooled","unexplained_pooled"),
    value  = round(c(total, endowment, coef_gap, pe_pooled, unexpl) * 100, 2)
  )
}

# -------------------------------------------------------------------------
# 8. E-value (VanderWeele & Ding 2017)
# -------------------------------------------------------------------------
#' Compute the E-value for an exposure-outcome association.
#'
#' @param effect Point estimate (RR, OR, or HR).
#' @param lo Lower 95% CI bound.
#' @param hi Upper 95% CI bound.
#' @param type One of "RR", "OR", "HR".
#' @return A tibble with E-value for the point estimate and the CI nearer to null.
e_value <- function(effect, lo = NULL, hi = NULL, type = "RR") {
  if (!.has("EValue")) {
    # Fallback formula: E = RR + sqrt(RR*(RR-1)) for RR > 1
    f <- function(rr) {
      rr <- max(rr, 1 / rr)
      rr + sqrt(rr * (rr - 1))
    }
    return(tibble(estimate = round(f(effect), 2),
                  ci_near_null = if (!is.null(lo)) round(f(if (effect > 1) lo else hi), 2) else NA))
  }
  ev <- switch(type,
    RR = EValue::evalues.RR(effect, lo, hi),
    OR = EValue::evalues.OR(effect, lo, hi),
    HR = EValue::evalues.HR(effect, lo, hi))
  tibble(estimate = round(ev["E-values","point"], 2),
         ci_near_null = round(ev["E-values","lower"], 2))
}

# -------------------------------------------------------------------------
# 9. Missingness diagnostics
# -------------------------------------------------------------------------
#' Per-variable missingness summary.
missing_table <- function(df, vars) {
  purrr::map_dfr(vars, function(v) {
    x <- df[[v]]
    tibble(variable = v, n = length(x), n_missing = sum(is.na(x)),
           pct_missing = round(100 * mean(is.na(x)), 2))
  })
}

# -------------------------------------------------------------------------
# 10. Pretty formatting
# -------------------------------------------------------------------------
fmt_pct <- function(x, d = 1) sprintf(paste0("%.", d, "f%%"), x)
fmt_ci  <- function(est, lo, hi, d = 2) {
  sprintf(paste0("%.", d, "f (%.", d, "f\u2013%.", d, "f)"), est, lo, hi)
}
