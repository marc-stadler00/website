# Destinations: country list, clickable world map, region sections.
# Used on the home page and on destinations/index.qmd.

suppressPackageStartupMessages({
  library(dplyr)
})

# _data/countries.csv columns:
#   country     English name, e.g. "Uganda"
#   region      your own travel region, e.g. "East Africa" (becomes a section)
#   page        folder name of the country page in destinations/, e.g. "uganda";
#               leave empty if there is no page yet
read_countries <- function(path = here::here("_data/countries.csv")) {
  readr::read_csv(path, show_col_types = FALSE,
                  col_types = readr::cols(.default = "c")) |>
    mutate(page = na_if(trimws(page), ""),
           iso3 = countrycode::countrycode(country, "country.name", "iso3c"),
           iso3 = coalesce(iso3, country))   # e.g. Kosovo has no ISO code
}

# A world map as plain SVG: no JavaScript, no external services, fast on phones.
# Countries with a page are dark and clickable, visited ones are light.
# link_prefix: path from the current page to the destinations folder,
#   "" on destinations/index.qmd, "destinations/" on the home page.
world_map <- function(countries, link_prefix = "", width = 1000, tolerance = 1.2) {
  w <- ggplot2::map_data("world")
  w <- w[w$lat > -57 & w$region != "Antarctica", ]
  w$iso3 <- suppressWarnings(countrycode::countrycode(w$region, "country.name", "iso3c"))

  # Miller projection, scaled to the SVG width
  k <- width / 360
  w$x <- (w$long + 180) * k
  phi <- w$lat * pi / 180
  w$y <- -1.25 * log(tan(pi / 4 + 0.4 * phi)) * (width / (2 * pi))

  # drop points closer than `tolerance` px to the previous kept point (smaller file)
  keep <- logical(nrow(w)); lx <- ly <- -1e9; lg <- -1
  for (i in seq_len(nrow(w))) {
    if (w$group[i] != lg || abs(w$x[i] - lx) + abs(w$y[i] - ly) > tolerance) {
      keep[i] <- TRUE; lx <- w$x[i]; ly <- w$y[i]; lg <- w$group[i]
    }
  }
  w <- w[keep, ]
  y0 <- min(w$y); w$y <- w$y - y0
  height <- ceiling(max(w$y))
  vb_width <- ceiling(max(w$x))   # far-east Russia runs past 180°

  # one path per country (all its islands together)
  w$key <- ifelse(is.na(w$iso3), w$region, w$iso3)
  rings <- split(w, w$group)
  ring_d <- vapply(rings, function(r) {
    if (nrow(r) < 3) return("")
    xy <- paste(round(r$x), round(r$y))
    paste0("M", paste(xy, collapse = " "), "Z")
  }, character(1))
  ring_key <- vapply(rings, function(r) r$key[1], character(1))
  ring_name <- vapply(rings, function(r) r$region[1], character(1))
  d_by_key <- tapply(ring_d, ring_key, paste, collapse = "")
  name_by_key <- tapply(ring_name, ring_key, `[`, 1)

  paths <- vapply(names(d_by_key), function(key) {
    row <- countries[!is.na(countries$iso3) & countries$iso3 == key, ]
    d <- d_by_key[[key]]
    if (nrow(row) == 0) {
      return(sprintf('<path d="%s"/>', d))
    }
    name <- htmltools::htmlEscape(row$country[1])
    if (is.na(row$page[1])) {
      return(sprintf('<path class="visited" d="%s"><title>%s (visited, no post yet)</title></path>', d, name))
    }
    sprintf('<a href="%s%s/"><path class="has-page" d="%s"><title>%s: read more</title></path></a>',
            link_prefix, row$page[1], d, name)
  }, character(1))

  svg <- paste0(
    '<div class="world-map"><svg viewBox="0 0 ', vb_width, ' ', height,
    '" role="img" aria-label="World map of the countries I have visited">',
    paste(paths, collapse = ""), '</svg>',
    '<p class="map-legend"><span class="key has-page"></span> Click to read',
    ' <span class="key visited"></span> Visited, no post yet</p></div>')
  cat("```{=html}\n", svg, "\n```\n", sep = "")
}

# Sections by region, in the order they first appear in countries.csv:
# "## Region", optional intro, then the countries.
region_sections <- function(countries, intros_path = here::here("_data/regions.csv")) {
  intros <- if (file.exists(intros_path)) {
    readr::read_csv(intros_path, show_col_types = FALSE)
  } else data.frame(region = character(), intro = character())
  for (r in unique(countries$region)) {   # same order as in countries.csv
    cs <- countries[countries$region == r, ] |> arrange(is.na(page), country)
    cat("\n\n## ", r, "\n\n", sep = "")
    intro <- intros$intro[intros$region == r]
    if (length(intro) == 1 && !is.na(intro)) cat(intro, "\n\n")
    items <- ifelse(is.na(cs$page),
                    paste0('<span class="country-chip">', cs$country, '</span>'),
                    paste0('<a class="country-chip has-page" href="', cs$page, '/">',
                           cs$country, ' →</a>'))
    cat('```{=html}\n<div class="country-chips">', paste(items, collapse = " "), '</div>\n```\n', sep = "")
  }
}

# One line of cost data for a country page, from all trips in _data/expenses.csv
country_cost_line <- function(country_name) {
  x <- readr::read_csv(here::here("_data/expenses.csv"), show_col_types = FALSE)
  x <- x[x$country == country_name, ]
  if (nrow(x) == 0) return("")
  days <- length(unique(as.Date(x$date)))
  sprintf("I spent **US$%s per day** on average over %d days here (everything except flights in and out).",
          formatC(sum(x$amount_usd) / days, format = "f", digits = 0), days)
}
