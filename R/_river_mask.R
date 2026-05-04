# Identify hex cells that overlap substantially with open water and
# return a mask that downstream scripts can apply.

suppressPackageStartupMessages({library(sf); library(dplyr); library(here)})

river_mask <- function(threshold = 0.4) {
  sp <- here("data","spatial")
  hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(26985)
  water <- read_sf(file.path(sp, "waterbodies.geojson")) |>
    st_make_valid() |> st_transform(26985) |>
    st_union()
  inter <- suppressWarnings(st_intersection(hex, water))
  inter$area_water <- as.numeric(st_area(inter))
  hex$area <- as.numeric(st_area(hex))
  hex_water <- hex |>
    st_drop_geometry() |>
    select(cell_id, area) |>
    left_join(inter |> st_drop_geometry() |> select(cell_id, area_water),
              by = "cell_id") |>
    mutate(area_water = replace_na(area_water, 0),
           pct_water = area_water / area,
           is_water = pct_water > threshold)
  hex_water |> select(cell_id, pct_water, is_water)
}
