# ==============================================================================
# 00_setup_packages.R
# Installs (if missing) and verifies all CRAN packages required for the project.
# ==============================================================================

required_packages <- c(
  "tidyverse",
  "lubridate",
  "scales",
  "patchwork",
  "knitr",
  "rmarkdown"
)

install_missing_packages <- function(pkgs) {
  installed <- rownames(installed.packages())
  missing_pkgs <- setdiff(pkgs, installed)

  if (length(missing_pkgs) > 0) {
    message("Installing missing packages: ", paste(missing_pkgs, collapse = ", "))
    install.packages(missing_pkgs, repos = "https://cloud.r-project.org", dependencies = TRUE)
  } else {
    message("All required packages are already installed.")
  }
}

install_missing_packages(required_packages)
