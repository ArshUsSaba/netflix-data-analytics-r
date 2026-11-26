# ==============================================================================
# utils.R
# Shared configuration, theme, color palette, and I/O helpers.
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(stringr)
  library(forcats)
  library(lubridate)
  library(ggplot2)
  library(scales)
})

# Netflix-inspired color palette
NETFLIX_COLORS <- c(
  "Movie"   = "#E50914",
  "TV Show" = "#221F1F",
  "Accent"  = "#B20710",
  "Muted"   = "#757575",
  "Light"   = "#F5F5F1"
)

#' Ensure required output directories exist before writing artifacts.
ensure_project_dirs <- function() {
  dirs <- c("data", "output", "output/tables", "output/plots", "report")
  for (d in dirs) {
    if (!dir.exists(d)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
  }
}

#' Consistent ggplot2 theme for Netflix Analytics charts.
theme_netflix <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title = element_text(face = "bold", size = base_size + 4, color = "#141414", margin = margin(b = 4)),
      plot.subtitle = element_text(size = base_size, color = "#555555", margin = margin(b = 12)),
      plot.caption = element_text(size = base_size - 3, color = "#777777", hjust = 0, margin = margin(t = 10)),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_line(color = "#EAEAEA"),
      panel.grid.major.y = element_line(color = "#EAEAEA"),
      axis.title = element_text(face = "bold", color = "#333333"),
      axis.text = element_text(color = "#333333"),
      legend.position = "top",
      legend.title = element_text(face = "bold"),
      strip.text = element_text(face = "bold", size = base_size, color = "#141414"),
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA)
    )
}

#' Save a ggplot object as a high-resolution PNG under output/plots/.
save_netflix_plot <- function(plot_obj, filename, width = 10, height = 6, dpi = 300) {
  ensure_project_dirs()
  out_path <- file.path("output", "plots", filename)
  ggsave(filename = out_path, plot = plot_obj, width = width, height = height, dpi = dpi, bg = "white")
  message("Saved plot: ", out_path)
  invisible(out_path)
}

#' Write a summary tibble to output/tables/ as CSV.
save_summary_table <- function(df, filename) {
  ensure_project_dirs()
  out_path <- file.path("output", "tables", filename)
  readr::write_csv(df, out_path)
  message("Saved table: ", out_path)
  invisible(out_path)
}

#' Split comma-separated multi-value columns (e.g., country, listed_in) cleanly.
explode_multi_col <- function(df, col_name, new_col_name = col_name) {
  df %>%
    filter(!is.na(.data[[col_name]]), .data[[col_name]] != "", .data[[col_name]] != "Unknown") %>%
    separate_rows(all_of(col_name), sep = ",") %>%
    mutate(!!new_col_name := str_squish(.data[[col_name]])) %>%
    filter(.data[[new_col_name]] != "")
}
