#!/usr/bin/env Rscript
# Install everything paper_template.qmd needs.
#   Rscript R/00_setup_packages.R
# Optional packages are installed too, but the template renders without them
# (each has a documented fallback in R/helpers.R).

required <- c(
  "arrow", "haven", "dplyr", "tidyr", "readr", "yaml", "glue", "broom",
  "purrr", "rlang", "survey", "srvyr", "ggplot2", "gt", "tibble"
)

optional <- c(
  "gtsummary",  # § 2 Table 1
  "poLCA",      # § 6 latent class analysis
  "bootnet",    # § 7 EBIC-glasso network + edge stability
  "qgraph",     # § 7 network plotting
  "EValue",     # § 9 E-values
  "mice",       # multiple imputation, when na_drop: false
  "knitr", "rmarkdown"
)

install_missing <- function(pkgs, label) {
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (!length(missing)) {
    message(sprintf("[%s] all present", label)); return(invisible(TRUE))
  }
  message(sprintf("[%s] installing: %s", label, paste(missing, collapse = ", ")))
  install.packages(missing, repos = "https://cloud.r-project.org")
}

install_missing(required, "required")
install_missing(optional, "optional")

still_missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(still_missing)) {
  stop("Required packages failed to install: ", paste(still_missing, collapse = ", "))
}
message("\nSetup complete. Next: quarto render paper_template.qmd -P config:configs/nph_triad.yml")
