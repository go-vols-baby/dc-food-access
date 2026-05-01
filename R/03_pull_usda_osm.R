library(tidyverse)
library(sf)
library(osmdata)

raw_dir <- here::here("data", "raw")
spatial_dir <- here::here("data", "spatial")

usda_zip <- file.path(raw_dir, "usda_food_access_2019.xlsx")
if (!file.exists(usda_zip)) {
  download.file(
    "https://www.ers.usda.gov/sites/default/files/_laserfiche/DataFiles/80591/FoodAccessResearchAtlasData2019.xlsx",
    usda_zip, mode = "wb"
  )
}

dc_bbox <- c(-77.12, 38.79, -76.91, 39.00)

osm_food <- opq(bbox = dc_bbox, timeout = 120) |>
  add_osm_features(features = list(
    "shop" = "supermarket",
    "shop" = "convenience",
    "shop" = "grocery",
    "shop" = "alcohol",
    "amenity" = "restaurant",
    "amenity" = "fast_food"
  )) |>
  osmdata_sf()

osm_points <- bind_rows(
  osm_food$osm_points |> st_as_sf(),
  osm_food$osm_polygons |> st_centroid() |> st_as_sf()
) |>
  filter(!is.na(shop) | !is.na(amenity)) |>
  select(any_of(c("osm_id","name","shop","amenity","brand","opening_hours",
                  "addr:street","addr:housenumber","addr:postcode")))

st_write(osm_points, file.path(spatial_dir, "osm_food_points.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

message("USDA + OSM pull complete.")
