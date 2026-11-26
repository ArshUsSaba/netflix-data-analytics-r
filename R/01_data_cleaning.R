# ==============================================================================
# 01_data_cleaning.R
# Loads raw Netflix catalog CSV, handles missing values, engineers features,
# and writes cleaned datasets for downstream EDA, plotting, and modeling.
# ==============================================================================

source("R/utils.R")
ensure_project_dirs()

raw_path <- file.path("data", "netflix_titles.csv")
if (!file.exists(raw_path)) {
  stop("Raw dataset not found at: ", raw_path)
}

message("Reading raw dataset from ", raw_path, " ...")
netflix_raw <- readr::read_csv(
  raw_path,
  col_types = cols(
    show_id      = col_character(),
    type         = col_character(),
    title        = col_character(),
    director     = col_character(),
    cast         = col_character(),
    country      = col_character(),
    date_added   = col_character(),
    release_year = col_integer(),
    rating       = col_character(),
    duration     = col_character(),
    listed_in    = col_character(),
    description  = col_character()
  ),
  na = c("", "NA", "N/A", "null")
)

# 1. Missing-value audit before cleaning
missing_audit <- tibble(
  column        = names(netflix_raw),
  missing_count = vapply(netflix_raw, function(x) sum(is.na(x)), integer(1)),
  missing_pct   = round(100 * missing_count / nrow(netflix_raw), 2)
) %>%
  arrange(desc(missing_count))

save_summary_table(missing_audit, "00_missing_values_audit.csv")

# 2. Clean strings, parse dates, split duration, and engineer features
netflix_clean <- netflix_raw %>%
  distinct(show_id, .keep_all = TRUE) %>%
  mutate(
    across(where(is.character), ~ str_squish(.x)),
    type         = factor(type, levels = c("Movie", "TV Show")),
    director     = replace_na(director, "Unknown"),
    cast         = replace_na(cast, "Unknown"),
    country      = replace_na(country, "Unknown"),
    rating       = replace_na(rating, "Not Rated"),
    date_added_parsed = suppressWarnings(lubridate::mdy(date_added)),
    year_added        = lubridate::year(date_added_parsed),
    month_added       = lubridate::month(date_added_parsed, label = TRUE, abbr = TRUE),
    duration_num      = suppressWarnings(as.integer(str_extract(duration, "^\\d+"))),
    duration_unit     = str_trim(str_remove(duration, "^\\d+")),
    primary_country   = str_squish(str_split_fixed(country, ",", 2)[, 1]),
    primary_genre     = str_squish(str_split_fixed(listed_in, ",", 2)[, 1]),
    is_us_production  = str_detect(country, "\\bUnited States\\b"),
    has_multiple_countries = str_detect(country, ","),
    release_decade    = paste0(floor(release_year / 10) * 10, "s"),
    catalog_lag_years = pmax(0L, year_added - release_year),
    rating_group = case_when(
      rating %in% c("TV-Y", "TV-Y7", "TV-Y7-FV", "G", "TV-G") ~ "Kids",
      rating %in% c("PG", "TV-PG")                           ~ "Family / PG",
      rating %in% c("PG-13", "TV-14")                        ~ "Teens (13-14+)",
      rating %in% c("R", "TV-MA", "NC-17")                   ~ "Mature (17+)",
      TRUE                                                   ~ "Unrated / Other"
    ),
    rating_group = factor(
      rating_group,
      levels = c("Kids", "Family / PG", "Teens (13-14+)", "Mature (17+)", "Unrated / Other")
    )
  )

# 3. Persist cleaned dataset
saveRDS(netflix_clean, file.path("data", "netflix_cleaned.rds"))
readr::write_csv(netflix_clean, file.path("data", "netflix_cleaned.csv"))

message(
  sprintf(
    "Data cleaning complete: %d rows, %d columns saved to data/netflix_cleaned.rds and .csv",
    nrow(netflix_clean), ncol(netflix_clean)
  )
)
