release <- "data/release/delhi_readings.parquet"
field_dir <- function() {
  root <- Sys.getenv("MISSING_WOMEN_RIDER_ROUTE_TOOL", "../missing-women-rider-route-tool")
  file.path(root, "exports/export-2026-05-24-174933")
}

check_readings <- function(x) {
  required <- c("id", "day", "itinerary_id", "part", "captured_at", "pm25", "co2",
                "latitude", "longitude", "co2_qc_pass", "field_reading", "photo_sha256")
  stopifnot(nrow(x) == 98, !anyNA(x[required]), !anyDuplicated(x$id),
            !anyDuplicated(x$photo_sha256), all(grepl("^[a-f0-9]{64}$", x$photo_sha256)),
            all(is.finite(x$pm25) & x$pm25 >= 0), all(is.finite(x$co2) & x$co2 >= 0),
            all(abs(x$latitude) <= 90), all(abs(x$longitude) <= 180),
            all(x$co2_qc_pass == (x$co2 >= 350)), sum(x$field_reading) == 97,
            sum(x$co2_qc_pass & x$field_reading) == 96)
  invisible(x)
}

read_field <- function() {
  x <- arrow::read_parquet(release)
  check_readings(x)
  x |>
    filter(field_reading) |>
    mutate(date = as.Date(captured_at, tz = "Asia/Kolkata"),
           co2_valid = if_else(co2_qc_pass, co2, NA_real_))
}
