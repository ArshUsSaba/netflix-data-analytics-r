# ==============================================================================
# 02_exploratory_analysis.R
# Computes key business KPIs and summary tables from the cleaned Netflix data.
# ==============================================================================

source("R/utils.R")
ensure_project_dirs()

clean_path <- file.path("data", "netflix_cleaned.rds")
if (!file.exists(clean_path)) {
  stop("Cleaned dataset not found. Run R/01_data_cleaning.R first.")
}

netflix <- readRDS(clean_path)

# 1. High-level KPI overview
kpi_overview <- tibble(
  metric = c(
    "Total Titles",
    "Movies",
    "TV Shows",
    "Unique Primary Countries",
    "Unique Primary Genres",
    "Earliest Release Year",
    "Latest Release Year",
    "Median Movie Duration (min)",
    "Median Catalog Lag (years)"
  ),
  value = c(
    as.character(nrow(netflix)),
    as.character(sum(netflix$type == "Movie", na.rm = TRUE)),
    as.character(sum(netflix$type == "TV Show", na.rm = TRUE)),
    as.character(n_distinct(netflix$primary_country[netflix$primary_country != "Unknown"])),
    as.character(n_distinct(netflix$primary_genre[!is.na(netflix$primary_genre)])),
    as.character(min(netflix$release_year, na.rm = TRUE)),
    as.character(max(netflix$release_year, na.rm = TRUE)),
    as.character(median(netflix$duration_num[netflix$type == "Movie"], na.rm = TRUE)),
    as.character(median(netflix$catalog_lag_years, na.rm = TRUE))
  )
)
save_summary_table(kpi_overview, "01_kpi_overview.csv")

# 2. Content type split
type_summary <- netflix %>%
  count(type, name = "count") %>%
  mutate(share_pct = round(100 * count / sum(count), 2))
save_summary_table(type_summary, "02_type_summary.csv")

# 3. Annual additions by content type
yearly_additions <- netflix %>%
  filter(!is.na(year_added)) %>%
  count(year_added, type, name = "titles_added") %>%
  arrange(year_added, type)
save_summary_table(yearly_additions, "03_yearly_additions.csv")

# 4. Monthly seasonality of additions
monthly_additions <- netflix %>%
  filter(!is.na(month_added)) %>%
  count(month_added, type, name = "titles_added") %>%
  arrange(month_added, type)
save_summary_table(monthly_additions, "04_monthly_additions.csv")

# 5. Top 15 producing countries (splitting multi-country co-productions)
top_countries <- netflix %>%
  explode_multi_col("country", "country_clean") %>%
  count(country_clean, type, name = "titles") %>%
  group_by(country_clean) %>%
  mutate(total_titles = sum(titles)) %>%
  ungroup() %>%
  arrange(desc(total_titles))
save_summary_table(top_countries, "05_country_breakdown.csv")

# 6. Top genres across catalog
top_genres <- netflix %>%
  explode_multi_col("listed_in", "genre") %>%
  count(genre, type, name = "titles") %>%
  group_by(genre) %>%
  mutate(total_titles = sum(titles)) %>%
  ungroup() %>%
  arrange(desc(total_titles))
save_summary_table(top_genres, "06_genre_breakdown.csv")

# 7. Maturity rating distribution
rating_summary <- netflix %>%
  count(rating, rating_group, type, name = "titles") %>%
  arrange(desc(titles))
save_summary_table(rating_summary, "07_rating_summary.csv")

# 8. Duration statistics (Movies in minutes, TV Shows in seasons)
movie_duration_stats <- netflix %>%
  filter(type == "Movie", !is.na(duration_num)) %>%
  summarise(
    n_movies      = n(),
    min_min       = min(duration_num),
    p25_min       = quantile(duration_num, 0.25),
    median_min    = median(duration_num),
    mean_min      = round(mean(duration_num), 1),
    p75_min       = quantile(duration_num, 0.75),
    max_min       = max(duration_num)
  )
save_summary_table(movie_duration_stats, "08_movie_duration_stats.csv")

tv_seasons_summary <- netflix %>%
  filter(type == "TV Show", !is.na(duration_num)) %>%
  count(duration_num, name = "shows") %>%
  rename(seasons = duration_num) %>%
  mutate(share_pct = round(100 * shows / sum(shows), 2)) %>%
  arrange(seasons)
save_summary_table(tv_seasons_summary, "09_tv_seasons_summary.csv")

# 9. Top 15 most prolific directors (excluding Unknown)
top_directors <- netflix %>%
  filter(director != "Unknown") %>%
  explode_multi_col("director", "director_name") %>%
  count(director_name, sort = TRUE, name = "titles") %>%
  slice_head(n = 15)
save_summary_table(top_directors, "10_top_directors.csv")

message("Exploratory analysis complete. Summary tables written to output/tables/.")
