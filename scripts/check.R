library(dplyr, warn.conflicts = FALSE)
source("R/readings.R")
source("R/analysis.R")
for (path in list.files(c("R", "scripts"), "[.]R$", full.names = TRUE)) parse(path)

# Check boundary truncation independently of the distribution of observed readings.
stopifnot(all(band_number(c(9.05, 9.1, 35.45, 35.5, 55.5, 125.5, 225.5)) == c(1, 2, 2, 3, 4, 5, 6)))
raw <- arrow::read_parquet(release)
x <- read_field()
s <- summaries(x)
# Published denominators and the original all-submission result are separate checks.
stopifnot(n_distinct(x$date) == 4, n_distinct(x$itinerary_id) == 18,
          abs(mean(raw$pm25) - 117.63673469) < 1e-7,
          median(x$pm25) == 94, abs(mean(x$pm25) - 118.6226804) < 1e-6,
          median(x$co2_valid, na.rm = TRUE) == 415,
          all(s$categories$n_readings == c(0, 0, 0, 76, 15, 6)),
          all(s$thresholds$n_readings == c(97, 97, 97, 21, 6)))
