library(dplyr, warn.conflicts = FALSE)
source("R/readings.R")
source("R/analysis.R")
x <- read_field()
tables <- summaries(x)
tables$daily <- x |>
  group_by(date) |>
  summarize(n = n(), routes = n_distinct(itinerary_id), pm_median = median(pm25),
            pm_mean = mean(pm25), pm_max = max(pm25), co2_n = sum(co2_qc_pass),
            co2_median = median(co2_valid, na.rm = TRUE))
stopifnot(sum(tables$daily$n) == nrow(x), sum(tables$daily$co2_n) == sum(x$co2_qc_pass))
dir.create("data/derived", showWarnings = FALSE)
for (key in names(tables)) arrow::write_parquet(tables[[key]], file.path("data/derived", paste0(key, ".parquet")))
print(tables$daily)
