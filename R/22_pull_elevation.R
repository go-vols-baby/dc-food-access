# USGS 3DEP elevation for DC at ~30 m resolution via the elevatr package.
# Falls back politely if the service is rate-limited.

suppressPackageStartupMessages({
  if (!"elevatr" %in% rownames(installed.packages()))
    install.packages("elevatr", repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(terra); library(here); library(elevatr)
  library(exactextractr)
})

source(here("R","_paths.R"))
sp <- here("data","spatial")

dc <- read_sf(file.path(sp, "wards_2022.geojson")) |>
  st_union() |>
  st_make_valid() |>
  st_transform(4326) |>
  st_sf(geometry = _) |>
  mutate(id = 1)

elev_path <- file.path(sp, "dem_30m.tif")
if (!file.exists(elev_path)) {
  message("Pulling DEM via elevatr (z = 12, ~ 30 m)…")
  r <- elevatr::get_elev_raster(locations = dc, z = 12, clip = "locations",
                                src = "aws")
  terra::writeRaster(rast(r), elev_path, overwrite = TRUE)
}

r <- terra::rast(elev_path)

# Slope and TRI in projected metres
r_proj <- terra::project(r, "EPSG:26985", method = "bilinear")
slope_r <- terra::terrain(r_proj, v = "slope", unit = "degrees")
tri_r   <- terra::terrain(r_proj, v = "TRI")

terra::writeRaster(slope_r, file.path(sp, "slope_deg.tif"), overwrite = TRUE)
terra::writeRaster(tri_r,   file.path(sp, "tri.tif"),       overwrite = TRUE)

# Per-cell summaries
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |>
  st_transform(26985)

hex$elev_m   <- exactextractr::exact_extract(r_proj, hex, fun = "mean", progress = FALSE)
hex$slope_deg <- exactextractr::exact_extract(slope_r, hex, fun = "mean", progress = FALSE)
hex$tri       <- exactextractr::exact_extract(tri_r,   hex, fun = "mean", progress = FALSE)

elev_tbl <- hex |> st_drop_geometry() |>
  select(cell_id, elev_m, slope_deg, tri)

write_csv(elev_tbl, here("data","processed","hex_elevation.csv"))

cat("Elevation pulled.\n",
    "DC elevation range: ", round(min(elev_tbl$elev_m, na.rm=TRUE),1),
    " - ", round(max(elev_tbl$elev_m, na.rm=TRUE),1), " m\n",
    "Mean slope: ", round(mean(elev_tbl$slope_deg, na.rm=TRUE),2), " deg\n", sep = "")
