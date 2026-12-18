library(dplyr, warn.conflicts = FALSE)
library(leaflet)
source("R/readings.R")
x <- read_field()
label <- sprintf("%s | PM2.5 %.1f µg/m³ | CO2 %s", x$date, x$pm25,
                 ifelse(x$co2_qc_pass, paste(x$co2, "ppm"), "excluded"))
palette <- colorNumeric("viridis", x$pm25)
map <- leaflet(x) |>
  addTiles() |>
  addCircleMarkers(lng = ~longitude, lat = ~latitude, radius = 6, weight = 1,
                   color = "#333333", fillColor = ~palette(pm25), fillOpacity = .85, label = label) |>
  addLegend(pal = palette, values = ~pm25, title = "PM2.5 (µg/m³)")
dir.create("figs", showWarnings = FALSE)
htmlwidgets::saveWidget(map, "figs/readings.html", title = "Delhi air readings")
