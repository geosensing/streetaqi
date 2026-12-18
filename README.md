# Air readings on Delhi streets

[Research note](ms/streetaqi.pdf) · [Source](ms/streetaqi.tex) · [Delhi readings](data/release/delhi_readings.parquet)

A rider photographed a portable monitor along 18 itineraries in Delhi on
May 13–16, 2026. The median of 97 fine particle readings was 94 µg/m³.
The median of 96 retained carbon dioxide readings was 415 ppm.
The observations describe the sampled visits. They cannot establish
population exposure or a daily air quality index.

## Reproduce the note

Run `make` with XeLaTeX and latexmk to compile the saved exhibits.
For the full analysis, install R 4.4 or newer and the following packages.

```r
install.packages(c("arrow", "digest", "dplyr", "ggplot2", "kableExtra",
                   "knitr", "patchwork", "tibble"))
```

Run `make paper` to regenerate the tables, figures and note. `make check`
also checks the denominators, threshold boundaries and published summaries.
Both start from the committed release. Neither requires photographs or API credentials.

| Stage | Responsibility |
|---|---|
| [00 Prepare data](scripts/00_prepare_data.R) | Verify the original field log and hash each photograph. Run separately when rebuilding the release. |
| [01 Summarize](scripts/01_summarize.R) | Summarize measurements by date and itinerary and count observations by concentration band. |
| [02 Figures](scripts/02_figures.R) | Plot daily observations, distributions and paired readings. |
| [03 Tables](scripts/03_tables.R) | Generate the table and manuscript values from the same summaries. |

For a local interactive map, install `leaflet` and `htmlwidgets` and run
`Rscript --vanilla scripts/map.R`. Open `figs/readings.html`. The map requests
OpenStreetMap tiles when opened. All analyses run offline.

## Data and exclusions

The unit is one submitted observation. Each `id` identifies a submission.
Itinerary and day together identify a route on a field day. They can contain
several stops. Use `captured_at` in Asia/Kolkata for the actual date.
The app's day numbers follow the planned routes and can be out of date order.

| Location | Contents |
|---|---|
| `data/release/delhi_readings.parquet` | All 98 submissions, original readings, image references, SHA-256 hashes and eligibility flags. |
| `data/derived/` | Rebuildable summaries. The itinerary table uses the first recorded coordinates in each group. |
| `data/raw/` | Optional local field cache. The original photos and logs stay in the rider export. |

The raw column named `co` records the monitor's CO₂ value. The monitor
displays CO separately. The May 10 photo shows a laptop, so its row has
`field_reading = FALSE`. The monitor in day 9 photo 021 displays 49 ppm.
Keep its PM2.5 measurement. For CO₂, also require `co2_qc_pass`, the project's
350 ppm minimum. Both flags preserve the original numeric values.

The [concentration bands](R/analysis.R) retain the earlier project's
[2024 U.S. EPA breakpoints](https://www.epa.gov/system/files/documents/2024-04/2024-pm-naaqs-fr-published.pdf#page=110).
We truncate PM2.5 to one decimal before classification. The labels serve
only to reproduce concentration counts for spot measurements.

## Rebuild the release

With the May 24 field export available, run
`Rscript --vanilla scripts/00_prepare_data.R`. The script reads
`exports/export-2026-05-24-174933/pollution_logs.csv` and its images under
`../missing-women-rider-route-tool`. Set `MISSING_WOMEN_RIDER_ROUTE_TOOL` to
use a different checkout. Missing photos or a changed field log stop the build.
Soundscape reads the release directly and verifies its checksum.

### Collection history

The [rider app export script](https://github.com/Arun3107/missing-women-rider-route-tool/blob/ab575f0/export_data.py)
writes the original pollution log and photo manifest. The [historical form
converter](https://github.com/Arun3107/missing-women-rider-route-tool/blob/18068c6/export.py)
describes the former JSON format. All 98 IDs, both readings, coordinates and
photo paths match the [May 24 rider form records](https://github.com/geosensing/streetaqi/blob/71e8f72/data/rider/delhi/readings.json).
Stage 00 now reads the field log directly.

The [archived Python project](https://github.com/geosensing/streetaqi/tree/7f063a16d9d5ebf051d8f5b4061edf9b38b6e9da)
contains the historical paid OCR clients, general import tools and review viewer.
The original rider records supply this analysis.

## License

MIT
