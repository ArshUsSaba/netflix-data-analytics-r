# ==============================================================================
# 04_modeling_insights.R
# Builds an interpretable logistic regression model predicting whether a title
# is a TV Show vs. Movie based on release year, addition year, rating group,
# US production status, and multi-country co-production status.
# Also runs monthly seasonality concentration and lag-time comparisons.
# ==============================================================================

source("R/utils.R")
ensure_project_dirs()

clean_path <- file.path("data", "netflix_cleaned.rds")
if (!file.exists(clean_path)) {
  stop("Cleaned dataset not found. Run R/01_data_cleaning.R first.")
}

netflix <- readRDS(clean_path)

# 1. Prepare modeling dataset
model_df <- netflix %>%
  filter(!is.na(year_added), !is.na(release_year), country != "Unknown") %>%
  mutate(
    is_tv_show = as.integer(type == "TV Show"),
    release_year_centered = release_year - 2015,
    year_added_centered   = year_added - 2018
  ) %>%
  select(
    show_id, is_tv_show, release_year_centered, year_added_centered,
    rating_group, is_us_production, has_multiple_countries, catalog_lag_years
  )

# Train / Test split (80/20 deterministic)
set.seed(42)
train_idx <- sample(seq_len(nrow(model_df)), size = floor(0.8 * nrow(model_df)))
train_df  <- model_df[train_idx, ]
test_df   <- model_df[-train_idx, ]

# 2. Fit binomial GLM (Logistic Regression)
logit_fit <- glm(
  is_tv_show ~ release_year_centered + year_added_centered +
    rating_group + is_us_production + has_multiple_countries,
  data   = train_df,
  family = binomial(link = "logit")
)

# Extract tidy coefficients & odds ratios without requiring broom
coef_mat <- summary(logit_fit)$coefficients
coef_table <- tibble(
  term       = rownames(coef_mat),
  estimate   = round(coef_mat[, "Estimate"], 4),
  std_error  = round(coef_mat[, "Std. Error"], 4),
  z_value    = round(coef_mat[, "z value"], 3),
  p_value    = signif(coef_mat[, "Pr(>|z|)"], 4),
  odds_ratio = round(exp(coef_mat[, "Estimate"]), 3)
)
save_summary_table(coef_table, "11_logit_coefficients.csv")

# 3. Evaluate on holdout test set
test_probs <- predict(logit_fit, newdata = test_df, type = "response")
test_preds <- as.integer(test_probs >= 0.5)

tp <- sum(test_preds == 1 & test_df$is_tv_show == 1)
tn <- sum(test_preds == 0 & test_df$is_tv_show == 0)
fp <- sum(test_preds == 1 & test_df$is_tv_show == 0)
fn <- sum(test_preds == 0 & test_df$is_tv_show == 1)

accuracy  <- (tp + tn) / nrow(test_df)
precision <- if ((tp + fp) > 0) tp / (tp + fp) else NA_real_
recall    <- if ((tp + fn) > 0) tp / (tp + fn) else NA_real_
f1_score  <- if (!is.na(precision) && !is.na(recall) && (precision + recall) > 0) {
  2 * precision * recall / (precision + recall)
} else {
  NA_real_
}

eval_metrics <- tibble(
  metric = c("Train Rows", "Test Rows", "Test Accuracy", "TV Show Precision", "TV Show Recall", "TV Show F1"),
  value  = round(c(nrow(train_df), nrow(test_df), accuracy, precision, recall, f1_score), 4)
)
save_summary_table(eval_metrics, "12_model_evaluation.csv")

# 4. Catalog lag comparison (years between theatrical/original release and Netflix addition)
lag_by_type <- netflix %>%
  filter(!is.na(catalog_lag_years)) %>%
  group_by(type) %>%
  summarise(
    titles     = n(),
    mean_lag   = round(mean(catalog_lag_years), 2),
    median_lag = median(catalog_lag_years),
    p90_lag    = quantile(catalog_lag_years, 0.90),
    .groups    = "drop"
  )
save_summary_table(lag_by_type, "13_catalog_lag_by_type.csv")

message("Modeling & statistical insights complete. Results saved to output/tables/.")
