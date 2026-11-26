# Netflix Data Analytics Mini-Project (R)

An end-to-end data analytics mini-project analyzing the Netflix Movies and TV Shows catalog (`netflix_titles.csv`) using **R** (`tidyverse`, `lubridate`, `ggplot2`, `scales`, `patchwork`, and base `stats::glm`).

## Project Structure

```text
netflix-data-analytics-r/
├── data/
│   └── netflix_titles.csv          # Raw Netflix catalog dataset (6,234 titles)
├── R/
│   ├── 00_setup_packages.R         # Installs missing CRAN dependencies
│   ├── utils.R                     # Shared color palette, ggplot2 theme, and I/O helpers
│   ├── 01_data_cleaning.R          # Missing-value audit, date parsing, feature engineering
│   ├── 02_exploratory_analysis.R   # KPI & summary CSV tables
│   ├── 03_visualizations.R         # 6 publication-ready PNG charts
│   └── 04_modeling_insights.R      # Logistic regression (TV Show vs. Movie) & lag analysis
├── report/
│   └── netflix_analytics_report.Rmd # R Markdown HTML analytical report
├── output/
│   ├── plots/                      # Generated PNG charts
│   └── tables/                     # Generated CSV summary tables
├── run_all.R                       # Master pipeline script
└── README.md
```

## Dataset Schema (`data/netflix_titles.csv`)

| Column | Description |
| :--- | :--- |
| `show_id` | Unique identifier for each title |
| `type` | Content format (`Movie` or `TV Show`) |
| `title` | Title name |
| `director` | Director(s) |
| `cast` | Cast list |
| `country` | Production country/countries |
| `date_added` | Date added to Netflix (`Month DD, YYYY`) |
| `release_year` | Original release year |
| `rating` | Maturity rating (`TV-MA`, `TV-14`, `PG-13`, etc.) |
| `duration` | Runtime in minutes (Movies) or seasons (TV Shows) |
| `listed_in` | Comma-separated genre categories |
| `description` | Short synopsis |

## Prerequisites

1. **Install R** (4.2+ recommended):
   - Windows (PowerShell):
     ```powershell
     winget install RProject.R
     ```
   - Or download from [CRAN](https://cran.r-project.org/bin/windows/base/).
   - *(Optional)* Install [RStudio](https://posit.co/download/rstudio-desktop/) or [Pandoc](https://pandoc.org/) if you want to render `report/netflix_analytics_report.Rmd` to HTML.

## How to Run

Open PowerShell or RStudio in the project root directory and run:

```powershell
Rscript run_all.R
```

You can also run each stage individually from the project root:

```powershell
Rscript R/00_setup_packages.R
Rscript R/01_data_cleaning.R
Rscript R/02_exploratory_analysis.R
Rscript R/03_visualizations.R
Rscript R/04_modeling_insights.R
```

## Generated Outputs

- **Cleaned Data**: `data/netflix_cleaned.rds` and `data/netflix_cleaned.csv`
- **Summary Tables (`output/tables/`)**:
  - `00_missing_values_audit.csv`
  - `01_kpi_overview.csv`
  - `02_type_summary.csv`
  - `03_yearly_additions.csv`
  - `04_monthly_additions.csv`
  - `05_country_breakdown.csv`
  - `06_genre_breakdown.csv`
  - `07_rating_summary.csv`
  - `08_movie_duration_stats.csv`
  - `09_tv_seasons_summary.csv`
  - `10_top_directors.csv`
  - `11_logit_coefficients.csv`
  - `12_model_evaluation.csv`
  - `13_catalog_lag_by_type.csv`
- **Visualizations (`output/plots/`)**:
  - `01_movies_vs_tvshows.png`
  - `02_content_growth_over_time.png`
  - `03_top_countries.png`
  - `04_top_genres.png`
  - `05_rating_distribution.png`
  - `06_duration_analysis.png`
- **HTML Report** *(when `rmarkdown` + Pandoc are available)*: `output/netflix_analytics_report.html`
