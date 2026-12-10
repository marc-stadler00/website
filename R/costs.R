# Helpers for cost tables and charts in posts.
# Used at the top of each guide with:  source(here::here("R/costs.R"))

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

# The category names every trip uses (keeps charts comparable across trips)
cost_categories <- c("Transport", "Accommodation", "Food", "Visa & fees",
                     "Activities & entry", "SIM & internet", "Other")

# Read all expenses, optionally for one trip.
# _data/expenses.csv columns: trip, date, country, category, description,
#                            amount_local, currency_local, amount_usd
read_costs <- function(trip_id = NULL, path = here::here("_data/expenses.csv")) {
  x <- readr::read_csv(path, show_col_types = FALSE)
  if (!is.null(trip_id)) x <- dplyr::filter(x, trip == trip_id)
  if (nrow(x) == 0) stop("No expenses found for trip '", trip_id, "'")
  x |>
    dplyr::mutate(category = factor(category, levels = cost_categories))
}

fmt_usd <- function(x, digits = 0) {
  paste0("US$", formatC(x, format = "f", digits = digits, big.mark = "'"))
}

# Number of travel days (first to last expense date, inclusive) unless given
trip_days <- function(costs) {
  as.integer(diff(range(as.Date(costs$date)))) + 1L
}

cost_summary <- function(costs, days = trip_days(costs)) {
  costs |>
    dplyr::group_by(category, .drop = TRUE) |>
    dplyr::summarise(total = sum(amount_usd), .groups = "drop") |>
    dplyr::mutate(per_day = total / days, share = total / sum(total)) |>
    dplyr::arrange(dplyr::desc(total))
}

# Table: Category | Total | Per day | Share, with a total row
cost_table <- function(costs, days = trip_days(costs)) {
  s <- cost_summary(costs, days)
  out <- data.frame(
    Category = c(as.character(s$category), "**Total**"),
    Total    = c(fmt_usd(s$total), paste0("**", fmt_usd(sum(s$total)), "**")),
    `Per day` = c(fmt_usd(s$per_day, 1),
                  paste0("**", fmt_usd(sum(s$total) / days, 1), "**")),
    Share    = c(paste0(round(100 * s$share), "%"), "100%"),
    check.names = FALSE
  )
  knitr::kable(out, align = c("l", "r", "r", "r"))
}

# Horizontal bar chart of spending per category
cost_chart <- function(costs, days = trip_days(costs)) {
  s <- cost_summary(costs, days)
  ggplot(s, aes(x = total, y = reorder(category, total))) +
    geom_col(fill = "#1f5f5b", width = 0.7) +
    geom_text(aes(label = fmt_usd(total)), hjust = -0.15, size = 3.6) +
    scale_x_continuous(expand = expansion(mult = c(0, 0.18)),
                       labels = function(x) fmt_usd(x)) +
    labs(x = NULL, y = NULL,
         subtitle = paste0(fmt_usd(sum(s$total)), " over ", days, " days (",
                           fmt_usd(sum(s$total) / days, 1), " per day)")) +
    theme_minimal(base_size = 13) +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.minor = element_blank())
}
