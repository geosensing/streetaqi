library(dplyr, warn.conflicts = FALSE)
library(knitr)
library(kableExtra)
source("R/readings.R")
x <- read_field()
s <- arrow::read_parquet("data/derived/summary.parquet")
daily <- arrow::read_parquet("data/derived/daily.parquet")
daily |>
  mutate(date = format(date, "%B %d"), across(c(n, routes, co2_n), as.character)) |>
  kable(format = "latex", booktabs = TRUE, align = "lrrrrrrr", digits = 1,
        col.names = c("Date", "Obs.", "Routes", "Median", "Mean", "Max.", "Obs.", "Median")) |>
  add_header_above(c(" " = 1, "Fine particles" = 5, "Carbon dioxide" = 2)) |>
  writeLines("tabs/daily.tex")

values <- list(
  Submitted = nrow(arrow::read_parquet(release)), Field = s$n_readings, Days = s$n_days,
  Routes = s$n_itineraries, Valid = s$n_co2_qc_pass, Median = s$pm25_median,
  Mean = sprintf("%.1f", s$pm25_mean), Lower = s$pm25_q25, Upper = s$pm25_q75,
  Max = s$pm25_max, NextMax = sort(x$pm25, decreasing = TRUE)[2],
  Trim = sprintf("%.1f", mean(sort(x$pm25, decreasing = TRUE)[-(1:2)])),
  Balanced = sprintf("%.1f", mean(daily$pm_mean)), Gas = s$co2_median,
  GasLow = s$co2_q25, GasHigh = s$co2_q75, Flag = x$co2[!x$co2_qc_pass]
)
stopifnot(all(lengths(values) == 1), !anyNA(unlist(values)))
writeLines(sprintf("\\newcommand{\\aq%s}{%s}", names(values), unlist(values)), "ms/values.tex")
