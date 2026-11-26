# ==============================================================================
# run_all.R
# Master entry point for the Netflix Data Analytics mini-project.
# Run from the project root directory: Rscript run_all.R
# ==============================================================================

message("=== Starting Netflix Data Analytics Pipeline ===")

source("R/00_setup_packages.R")
source("R/01_data_cleaning.R")
source("R/02_exploratory_analysis.R")
source("R/03_visualizations.R")
source("R/04_modeling_insights.R")

if (requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available()) {
  message("Rendering R Markdown report...")
  rmarkdown::render(
    input         = "report/netflix_analytics_report.Rmd",
    output_dir    = "output",
    output_file   = "netflix_analytics_report.html",
    knit_root_dir = getwd(),
    quiet         = TRUE
  )
  message("Report rendered to output/netflix_analytics_report.html")
} else {
  message("Skipping HTML report render (requires 'rmarkdown' and Pandoc, e.g., via RStudio or Pandoc CLI).")
}

message("=== Pipeline Complete ===")
