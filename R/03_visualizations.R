# ==============================================================================
# 03_visualizations.R
# Generates publication-quality ggplot2 visualizations in output/plots/.
# ==============================================================================

source("R/utils.R")
ensure_project_dirs()

suppressPackageStartupMessages(library(patchwork))

clean_path <- file.path("data", "netflix_cleaned.rds")
if (!file.exists(clean_path)) {
  stop("Cleaned dataset not found. Run R/01_data_cleaning.R first.")
}

netflix <- readRDS(clean_path)

# ------------------------------------------------------------------------------
# Plot 1: Movies vs. TV Shows Composition
# ------------------------------------------------------------------------------
type_df <- netflix %>%
  count(type) %>%
  mutate(
    pct = n / sum(n),
    label = sprintf("%s\n(%s)", comma(n), percent(pct, accuracy = 0.1))
  )

p1 <- ggplot(type_df, aes(x = type, y = n, fill = type)) +
  geom_col(width = 0.55, show.legend = FALSE) +
  geom_text(aes(label = label), vjust = -0.35, fontface = "bold", size = 4.2) +
  scale_fill_manual(values = NETFLIX_COLORS[c("Movie", "TV Show")]) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.16))) +
  labs(
    title = "Netflix Catalog Composition: Movies vs. TV Shows",
    subtitle = "Movies account for roughly two-thirds of all titles in the dataset",
    x = NULL,
    y = "Number of Titles",
    caption = "Source: Netflix Titles Dataset | Generated in R with ggplot2"
  ) +
  theme_netflix() +
  theme(panel.grid.major.x = element_blank())

save_netflix_plot(p1, "01_movies_vs_tvshows.png", width = 8, height = 5.5)

# ------------------------------------------------------------------------------
# Plot 2: Annual Content Additions Trend (2013 - Latest Full/Partial Year)
# ------------------------------------------------------------------------------
yearly_df <- netflix %>%
  filter(!is.na(year_added), year_added >= 2013) %>%
  count(year_added, type)

p2 <- ggplot(yearly_df, aes(x = year_added, y = n, color = type, group = type)) +
  geom_line(linewidth = 1.3) +
  geom_point(size = 2.8) +
  scale_color_manual(values = NETFLIX_COLORS[c("Movie", "TV Show")]) +
  scale_x_continuous(breaks = sort(unique(yearly_df$year_added))) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Annual Netflix Catalog Additions Over Time",
    subtitle = "Rapid expansion from 2015 onward across both Movies and TV Shows",
    x = "Year Added to Netflix",
    y = "Titles Added",
    color = "Content Type",
    caption = "Note: Filtered to years >= 2013 for visual clarity."
  ) +
  theme_netflix()

save_netflix_plot(p2, "02_content_growth_over_time.png", width = 10, height = 5.8)

# ------------------------------------------------------------------------------
# Plot 3: Top 10 Content-Producing Countries
# ------------------------------------------------------------------------------
country_exploded <- netflix %>%
  explode_multi_col("country", "country_clean")

top10_country_names <- country_exploded %>%
  count(country_clean, sort = TRUE) %>%
  slice_head(n = 10) %>%
  pull(country_clean)

p3_df <- country_exploded %>%
  filter(country_clean %in% top10_country_names) %>%
  count(country_clean, type) %>%
  group_by(country_clean) %>%
  mutate(total = sum(n)) %>%
  ungroup() %>%
  mutate(country_clean = fct_reorder(country_clean, total))

p3 <- ggplot(p3_df, aes(x = country_clean, y = n, fill = type)) +
  geom_col(width = 0.72) +
  coord_flip() +
  scale_fill_manual(values = NETFLIX_COLORS[c("Movie", "TV Show")]) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "Top 10 Content-Producing Countries on Netflix",
    subtitle = "Counted across all listed production countries (co-productions included)",
    x = NULL,
    y = "Number of Titles",
    fill = "Content Type",
    caption = "Source: Netflix Titles Dataset"
  ) +
  theme_netflix() +
  theme(panel.grid.major.y = element_blank())

save_netflix_plot(p3, "03_top_countries.png", width = 10, height = 6.2)

# ------------------------------------------------------------------------------
# Plot 4: Top 12 Genres Across Catalog
# ------------------------------------------------------------------------------
genre_exploded <- netflix %>%
  explode_multi_col("listed_in", "genre")

top12_genres <- genre_exploded %>%
  count(genre, sort = TRUE) %>%
  slice_head(n = 12) %>%
  pull(genre)

p4_df <- genre_exploded %>%
  filter(genre %in% top12_genres) %>%
  count(genre, type) %>%
  group_by(genre) %>%
  mutate(total = sum(n)) %>%
  ungroup() %>%
  mutate(genre = fct_reorder(genre, total))

p4 <- ggplot(p4_df, aes(x = genre, y = n, fill = type)) +
  geom_col(width = 0.72) +
  coord_flip() +
  scale_fill_manual(values = NETFLIX_COLORS[c("Movie", "TV Show")]) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "Top 12 Genres on Netflix",
    subtitle = "International Movies, Dramas, and Comedies lead catalog volume",
    x = NULL,
    y = "Number of Appearances",
    fill = "Content Type",
    caption = "Titles may belong to multiple genres."
  ) +
  theme_netflix() +
  theme(panel.grid.major.y = element_blank())

save_netflix_plot(p4, "04_top_genres.png", width = 10, height = 6.5)

# ------------------------------------------------------------------------------
# Plot 5: Maturity Rating Distribution
# ------------------------------------------------------------------------------
p5_df <- netflix %>%
  count(rating, type) %>%
  group_by(rating) %>%
  mutate(total = sum(n)) %>%
  ungroup() %>%
  filter(total >= 15) %>%
  mutate(rating = fct_reorder(rating, total))

p5 <- ggplot(p5_df, aes(x = rating, y = n, fill = type)) +
  geom_col(position = "dodge", width = 0.72) +
  coord_flip() +
  scale_fill_manual(values = NETFLIX_COLORS[c("Movie", "TV Show")]) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "Catalog Distribution by Maturity Rating",
    subtitle = "TV-MA and TV-14 dominate both Movies and TV Shows (ratings with >= 15 titles)",
    x = "Rating",
    y = "Number of Titles",
    fill = "Content Type",
    caption = "Source: Netflix Titles Dataset"
  ) +
  theme_netflix() +
  theme(panel.grid.major.y = element_blank())

save_netflix_plot(p5, "05_rating_distribution.png", width = 10, height = 6)

# ------------------------------------------------------------------------------
# Plot 6: Duration Analysis (Movies Runtime + TV Show Seasons)
# ------------------------------------------------------------------------------
movies_dur <- netflix %>% filter(type == "Movie", !is.na(duration_num))
median_dur <- median(movies_dur$duration_num)

p6a <- ggplot(movies_dur, aes(x = duration_num)) +
  geom_histogram(binwidth = 10, fill = NETFLIX_COLORS[["Movie"]], color = "white", alpha = 0.9) +
  geom_vline(xintercept = median_dur, linetype = "dashed", color = "#141414", linewidth = 0.9) +
  annotate(
    "text",
    x = median_dur + 8,
    y = Inf,
    vjust = 1.6,
    hjust = 0,
    label = paste0("Median: ", median_dur, " min"),
    fontface = "bold",
    color = "#141414"
  ) +
  scale_x_continuous(breaks = seq(0, 300, by = 30)) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Movie Runtime Distribution",
    x = "Duration (Minutes)",
    y = "Number of Movies"
  ) +
  theme_netflix()

tv_dur <- netflix %>%
  filter(type == "TV Show", !is.na(duration_num)) %>%
  mutate(season_bucket = if_else(duration_num >= 5, "5+ Seasons", paste0(duration_num, ifelse(duration_num == 1, " Season", " Seasons")))) %>%
  count(season_bucket) %>%
  mutate(season_bucket = factor(
    season_bucket,
    levels = c("1 Season", "2 Seasons", "3 Seasons", "4 Seasons", "5+ Seasons")
  ))

p6b <- ggplot(tv_dur, aes(x = season_bucket, y = n)) +
  geom_col(fill = NETFLIX_COLORS[["TV Show"]], width = 0.6) +
  geom_text(aes(label = comma(n)), vjust = -0.4, fontface = "bold", size = 3.8) +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.14))) +
  labs(
    title = "TV Show Season Counts",
    x = "Number of Seasons",
    y = "Number of TV Shows"
  ) +
  theme_netflix() +
  theme(panel.grid.major.x = element_blank())

p6 <- (p6a | p6b) +
  plot_annotation(
    title = "Content Length Patterns: Movies vs. TV Shows",
    subtitle = "Most Netflix movies cluster around 90-110 minutes; most TV series have 1 season",
    caption = "Source: Netflix Titles Dataset | Generated in R with ggplot2 + patchwork"
  )

save_netflix_plot(p6, "06_duration_analysis.png", width = 12, height = 5.5)

message("All 6 visualizations generated in output/plots/.")
