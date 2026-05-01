library(tidyverse)
library(tidycensus)
library(sf)

spatial_dir <- here::here("data", "spatial")
raw_dir <- here::here("data", "raw")
dir.create(spatial_dir, recursive = TRUE, showWarnings = FALSE)

vars <- c(
  median_hh_income     = "B19013_001",
  pop_total            = "B03002_001",
  pop_white_nh         = "B03002_003",
  pop_black_nh         = "B03002_004",
  pop_hisp             = "B03002_012",
  pop_below_poverty    = "B17001_002",
  pop_poverty_universe = "B17001_001",
  hh_no_vehicle        = "B08201_002",
  hh_total             = "B08201_001",
  hh_snap              = "B22003_002",
  hh_snap_universe     = "B22003_001"
)

acs_tract <- get_acs(
  geography = "tract", state = "DC", year = 2023,
  variables = vars, output = "wide", geometry = TRUE
) |>
  st_transform(4326)

st_write(acs_tract, file.path(spatial_dir, "acs_tract_2023.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

acs_bg <- get_acs(
  geography = "block group", state = "DC", year = 2023,
  variables = c(median_hh_income = "B19013_001",
                pop_total        = "B03002_001",
                hh_no_vehicle    = "B08201_002",
                hh_total         = "B08201_001"),
  output = "wide", geometry = TRUE
) |>
  st_transform(4326)

st_write(acs_bg, file.path(spatial_dir, "acs_blockgroup_2023.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

fed_workers <- get_acs(
  geography = "tract", state = "DC", year = 2023,
  variables = c(workers_total = "C24060_001",
                workers_fed   = "C24060_028"),
  output = "wide", geometry = FALSE
)
write_csv(fed_workers, file.path(raw_dir, "acs_federal_workers_tract.csv"))

message("Census pull complete.")
