# Preserve the original concentration bands for descriptive comparisons only.
limits <- c(9, 35.4, 55.4, 125.4, 225.4)
bands <- c("Good", "Moderate", "Unhealthy for Sensitive Groups",
           "Unhealthy", "Very Unhealthy", "Hazardous")
threshold_labels <- c(paste(bands[2:5], "or worse"), bands[6])
band_number <- function(pm25) {
  stopifnot(all(is.finite(pm25)), all(pm25 >= 0))
  findInterval(floor(10 * pm25) / 10, limits, left.open = TRUE) + 1L
}

summaries <- function(x) {
  stopifnot(nrow(x) > 0, any(x$co2_qc_pass))
  x <- mutate(x, co2_valid = if_else(co2_qc_pass, co2, NA_real_), band = band_number(pm25))
  stats <- list(mean = mean, median = median, std = sd, min = min, max = max)
  overall <- c(stats, list(q25 = function(z) quantile(z, .25), q75 = function(z) quantile(z, .75)))
  describe <- function(z, functions, prefix) {
    values <- vapply(functions, function(f) if (length(z)) f(z) else NA_real_, numeric(1))
    tibble::as_tibble_row(setNames(values, paste0(prefix, "_", names(values))))
  }
  summary <- bind_cols(
    tibble(n_readings = nrow(x), n_co2_qc_pass = sum(x$co2_qc_pass),
           n_days = n_distinct(x$day), n_itineraries = n_distinct(x$itinerary_id)),
    describe(x$pm25, overall, "pm25"), describe(na.omit(x$co2_valid), overall, "co2")
  )
  categories <- tibble(category = bands, n_readings = tabulate(x$band, length(bands)),
                       share_of_readings = n_readings / nrow(x))
  thresholds <- tibble(threshold_ug_m3 = limits, category_or_worse = threshold_labels,
                       n_readings = nrow(x) - cumsum(categories$n_readings)[seq_along(limits)],
                       share_of_readings = n_readings / nrow(x))
  # The old 'per_stop' table grouped all measurements on one itinerary and day.
  itineraries <- x |>
    group_by(day, itinerary_id) |>
    summarize(
      n_readings = n(), n_co2_qc_pass = sum(co2_qc_pass),
      describe(pm25, stats, "pm25"), describe(na.omit(co2_valid), stats, "co2"),
      latitude = first(latitude), longitude = first(longitude),
      tibble::as_tibble_row(setNames(vapply(seq_along(limits), function(k) mean(band > k), 0),
                             paste0("share_", gsub(" ", "_", tolower(threshold_labels))))),
      .groups = "drop"
    )
  stopifnot(sum(categories$n_readings) == nrow(x), sum(itineraries$n_readings) == nrow(x),
            sum(itineraries$n_co2_qc_pass) == sum(x$co2_qc_pass))
  list(summary = summary, thresholds = thresholds, categories = categories, itineraries = itineraries)
}
