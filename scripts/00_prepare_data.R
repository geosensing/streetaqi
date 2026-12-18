library(dplyr, warn.conflicts = FALSE)
source("R/readings.R")
path <- file.path(field_dir(), "pollution_logs.csv")
stopifnot(digest::digest(file = path, algo = "sha256") ==
            "c70e15205f5266517830d602a6f2e6e7ab8367e902871fc6d7a01d16fdc63131")
raw <- read.csv(path, colClasses = c(note = "character"))
# The form stores the CO2 display under 'co'. The instrument has a separate CO field.
x <- raw |>
  transmute(
    id, day, itinerary_id, part, title,
    captured_at = as.POSIXct(sub("+00:00", "+0000", captured_at, fixed = TRUE), format = "%Y-%m-%dT%H:%M:%OS%z", tz = "UTC"),
    pm25 = as.numeric(pm25), co2 = as.numeric(co), co2_qc_pass = co2 >= 350,
    latitude, longitude, note, image_local_path = local_image_path,
    image_remote_url = remote_image_url,
    photo_sha256 = vapply(file.path(field_dir(), local_image_path), function(p) {
      digest::digest(file = p, algo = "sha256")
    }, "", USE.NAMES = FALSE),
    # This submission shows a laptop screen and keyboard.
    field_reading = id != "d38b2475-319d-4fad-aff1-c2c6beb59fd3"
  )
check_readings(x)
# Avoid changing a downstream checksum for a change in the Parquet writer.
if (file.exists(release)) {
  prior <- arrow::read_parquet(release)
  stopifnot(identical(names(prior), names(x)), isTRUE(all.equal(prior, x, check.attributes = FALSE)),
            identical(as.numeric(prior$captured_at), as.numeric(x$captured_at)))
} else {
  tmp <- tempfile(tmpdir = dirname(release))
  arrow::write_parquet(x, tmp)
  stopifnot(isTRUE(all.equal(x, arrow::read_parquet(tmp), check.attributes = FALSE)),
            file.rename(tmp, release))
}
print(table(field = x$field_reading, co2_pass = x$co2_qc_pass))
