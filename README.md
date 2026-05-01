# DC Food Access · Heat · Restaurant Closures

An exploratory data project on Washington, DC. Looks at the intersection of
food access, urban heat, demographic stress, and recent restaurant
cancellation patterns — with the longer aim of understanding how the city's
physical geography shapes opportunity.

## Layout

```
R/                  # numbered analysis pipeline (00–17)
data/
  raw/              # small raw inputs (CSVs, NOAA digests)
  spatial/          # cleaned GeoJSON layers
  processed/        # joined / derived tables
output/             # publication-quality PDFs, PNGs, interactive HTMLs
```

Heavy raw data (PRISM grids, 311 service requests, BBL, impervious-surface
polygons) lives outside this folder — at `C:/dc-data/` by default — so the
project stays portable. Override the location via the `DC_DATA_LOCAL`
environment variable. The path helper in [R/_paths.R](R/_paths.R) does the
lookup automatically.

## Run order (rough)

```r
source("R/00_setup.R")
source("R/01_pull_dc_open_data.R")
source("R/02_pull_census.R")
source("R/03_pull_usda_osm.R")
source("R/05_pull_noaa.R")
source("R/06_pull_bbl.R")
source("R/10_pull_climate_layers.R")
source("R/11_pull_prism.R")

source("R/07_eda.R")
source("R/08_historical_charts.R")
source("R/09_liquor_history.R")
source("R/12_composite.R")
source("R/13_explorer.R")
source("R/14_scatter_pdf.R")
source("R/17_neighborhood_cards.R")
```

## Outputs worth opening

- `output/01_explorer.html` — interactive Leaflet + DT explorer with crosstalk filters
- `output/heat_poverty_packet.pdf` — 10-page scatter packet
- `output/neighborhood_cards.pdf` — 5 central-DC profile cards
- `output/composite_burden_map.png` — heat × poverty × food × no-vehicle
- `output/EDA.md` — per-dataset profile

## Data sources

- DC Open Data (ArcGIS Hub) — grocery, liquor licences, metro, wards, heat sensitivity, impervious, 311
- Census Bureau ACS 5-year (2019–2023) — tracts and block groups
- NOAA GHCN-Daily — Reagan National + Dulles, 1941–2026
- USDA Food Access Research Atlas 2019
- PRISM monthly precipitation grids 1981–2025
- OpenStreetMap (Overpass API) — DC food points
- DC DCRA Feeds — Basic Business Licenses (current)

## License

Data licensing follows each source. Code: MIT.
