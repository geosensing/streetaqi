library(dplyr, warn.conflicts = FALSE)
library(ggplot2)
library(patchwork)
source("R/readings.R")
source("R/theme.R")
x <- read_field() |> mutate(day_label = factor(format(date, "%b %d"), levels = format(sort(unique(date), decreasing = TRUE), "%b %d")))
daily <- arrow::read_parquet("data/derived/daily.parquet")
panel <- function(measure, label, midpoint) {
  data <- x[!is.na(x[[measure]]), ]
  ggplot(data, aes(.data[[measure]], day_label)) +
    geom_point(position = position_jitter(width = 0, height = .16, seed = 1),
               color = paper_palette["muted"], size = 1.2, alpha = .7) +
    geom_point(data = daily, aes(.data[[midpoint]], format(date, "%b %d")),
               shape = 18, size = 3.8, color = paper_palette["accent"]) +
    scale_x_continuous(limits = c(0, NA), expand = expansion(mult = c(.01, .05))) +
    labs(x = label, y = NULL) + theme_paper()
}
pm <- panel("pm25", expression(PM[2.5]~(mu*g/m^3)), "pm_median")
gas <- panel("co2_valid", expression(CO[2]~(ppm)), "co2_median")
save_figure(pm + gas, "daily", 6.5, 2.1)

histogram <- function(key, width, label) {
  ggplot(x, aes(.data[[key]])) +
    geom_histogram(binwidth = width, boundary = 0, fill = paper_palette["muted"],
                   color = "white", na.rm = TRUE) +
    labs(x = label, y = "Readings") + theme_paper()
}
save_figure(histogram("pm25", 20, pm$labels$x) + histogram("co2_valid", 50, gas$labels$x),
            "histograms", 6.5, 2.8)
scatter <- ggplot(filter(x, co2_qc_pass), aes(pm25, co2)) +
  geom_point(size = 1.6, alpha = .7, color = paper_palette["accent"]) +
  labs(x = pm$labels$x, y = gas$labels$x) + theme_paper()
save_figure(scatter, "scatter", 5, 3.3)
