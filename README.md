# The Human Geography of Washington, DC

A 100-metre hexagonal grid over the District of Columbia, 5,336 cells, each
carrying 62 variables drawn from 13 public data sources: elevation, tree canopy,
impervious surface, air temperature, household income, poverty, race, vehicle
access, distance to the nearest grocery store and Metro station, and
block-level census history back to 1940. Five clustering methods are run on the
grid to see whether the city's familiar regions fall out of the data on their
own. They do. The project ships an interactive Leaflet explorer, a 59-page
Human Geography packet, and a set of cluster typology maps.

Write-up and interactive map:
<https://go-vols-baby.github.io/projects/dc-food-access/>

## Headline figures

**Demographic typology.** k-means on income, poverty, vehicle access, SNAP,
race composition and density. Five regions, named after where they sit.

![C3 demographic typology](figures/cluster_C3_demographic.png)

| Region | Cells | Median income | Poverty | Canopy | Air temp |
|---|---:|---:|---:|---:|---:|
| Upper Northwest | 872 | $231,000 | 4% | 55% | 33.1 C |
| Inner West | 1,283 | $144,000 | 8% | 30% | 34.7 C |
| North Central | 384 | $104,000 | 14% | 30% | 35.4 C |
| Northeast | 710 | $99,000 | 10% | 34% | 34.6 C |
| East of the River | 1,172 | $57,000 | 25% | 33% | 34.4 C |

**Physical microclimates.** k-means on elevation, slope, canopy, impervious
surface, air temperature and the urban heat island index.

![C1 physical microclimates](figures/cluster_C1_physical.png)

**Access.** k-means on distance to grocery, Metro, bus, pharmacy and farmers
market, plus counts within walking range.

![C2 access typology](figures/cluster_C2_access.png)

**Distance to the nearest grocery store.** 55% of cells are more than 800 m
away; 19% are more than a mile.

![Distance to nearest grocery store](figures/grocery_distance.png)

**Heat Sensitivity Exposure Index.** DC's own 2018 composite of heat exposure
and vulnerability, interpolated to the grid.

![Heat sensitivity](figures/heat_sensitivity.png)

**Composite burden by tract.** Mean of four 0-1 scores: heat sensitivity,
poverty, grocery distance, share of households without a vehicle.

![Composite burden](figures/composite_burden_map.png)

## What is in the repo

```
R/                       numbered pipeline (pulls, hex grid, clusters, packet)
data/spatial/            cleaned GeoJSON and raster layers
data/processed/          hex master table and cluster assignments
figures/                 web-size maps used in this README and on the site
output/                  explorer HTML, PNG maps, PDF packets
paper/cluster_packets/   Quarto source and PDF of the 59-page packet
paper/                   background note and summary statistics
literature/              reading notes and the original research plan
```

Outputs worth opening:

- `output/01_explorer.html` with `output/lib/`: Leaflet + DT explorer with crosstalk filters
- `paper/cluster_packets/main_packet.pdf`: 59-page Human Geography packet, one map per variable
- `output/cluster_packet.pdf`: the five cluster systems side by side with centroid tables
- `output/neighborhood_cards.pdf`: five central-DC profile cards
- `output/heat_poverty_packet.pdf`: heat and poverty scatter packet

## Data sources

| Source | Used for |
|---|---|
| DC Open Data (DCGIS) | grocery stores, farmers markets, pharmacies, liquor licences, wards, Metro stations, bus stops, tree canopy 2020, water, neighborhood clusters |
| DC Heat Sensitivity Exposure Index 2018 (DOEE) | HSEI, air temperature, impervious surface, tree cover by tract |
| Census ACS 5-year 2019-2023 | income, poverty, race, vehicle access, SNAP |
| Decennial Census 2000, 2010, 2020 | race by tract over time |
| GWU Center for Washington Area Studies | block-level census housing and race, 1940-1970 |
| Mapping Inequality (University of Richmond) | 1937 HOLC grades |
| USGS 3DEP | 30 m elevation, slope, terrain ruggedness |
| NLCD | impervious surface 2001-2021 |
| NOAA GHCN-Daily | daily temperature at Reagan National and Dulles, 1941-2025 |
| PRISM | monthly precipitation by tract, 1981-2025 |
| USDA Food Access Research Atlas 2019 | low-income, low-access tract flags |
| OpenStreetMap (Overpass) | food points |
| DC DCRA | Basic Business Licenses |

Heavy raw files (PRISM grids, 311 requests, business licences) live outside the
repo at `C:/dc-data` by default. Override with the `DC_DATA_LOCAL` environment
variable; `R/_paths.R` resolves the location.

## How to run

Needs R 4.4+, a Census API key in `~/.Renviron` as `CENSUS_API_KEY`, and
Quarto with TinyTeX for the packet. Packages install on first use.

```r
source("R/00_setup.R")

# pulls
for (f in c("01_pull_dc_open_data","02_pull_census","03_pull_usda_osm",
            "05_pull_noaa","06_pull_bbl","10_pull_climate_layers","11_pull_prism",
            "22_pull_elevation","23_pull_holc","26_pull_historical_census",
            "40_pull_decennial","41_pull_nlcd","43_pull_water_neighborhoods"))
  source(file.path("R", paste0(f, ".R")))

# hex grid and master table
for (f in c("20_hex_grid","25_merge_elevation","27_merge_historical",
            "29_attach_decennial_to_master"))
  source(file.path("R", paste0(f, ".R")))

# clusters, packet, web figures
for (f in c("31_cluster_C1_physical","32_cluster_C2_built","33_cluster_C3_demographic",
            "34_cluster_C4_combined","36_cluster_C6_hierarchical","37_cluster_packet",
            "38_web_figures"))
  source(file.path("R", paste0(f, ".R")))

# tract-level composite and the interactive explorer
source("R/12_composite.R"); source("R/13_explorer.R")
```

```sh
quarto render paper/cluster_packets/main_packet.qmd
```

`R/35_cluster_C5_skater.R` (spatially constrained SKATER clustering) is
written but not run: the minimum spanning tree is too slow on the full grid.

## License

Code: MIT. Data licensing follows each source.
