# Build the 100 m hex grid that becomes the analytical canvas, and join the
# layers we already have on disk to it.
#
# Conventions:
#   - 100 m apothem (= 200 m flat-to-flat). Cell area ~26,000 m^2.
#   - Projected to EPSG:26985 (Maryland State Plane NAD83 metres) for
#     metric work, transformed back to 4326 only for export.
#   - One row per cell. Cell id = stable integer.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})
source(here("R","_paths.R"))

sp <- here("data","spatial")

# ---- DC boundary as the clipping mask ----
wards   <- read_sf(file.path(sp, "wards_2022.geojson")) |> st_transform(26985)
dc      <- st_union(wards) |> st_make_valid()

# ---- hex grid ----
APOTHEM_M <- 100
grid <- st_make_grid(dc, cellsize = 2 * APOTHEM_M, square = FALSE)
hex  <- st_sf(cell_id = seq_along(grid), geometry = grid) |>
  st_filter(dc, .predicate = st_intersects)

cat("Hex cells over DC: ", nrow(hex), "\n", sep = "")
cat("Cell area (m^2):    ", round(as.numeric(st_area(hex[1,])),1), "\n", sep = "")

# ---- helpers ----
join_areal <- function(target, source, vars) {
  source_t <- st_transform(source, st_crs(target))
  out <- suppressWarnings(
    st_interpolate_aw(source_t[vars], target, extensive = FALSE,
                       keep_NA = TRUE)
  )
  st_drop_geometry(out) |> as_tibble()
}

join_majority <- function(target, source, var) {
  src <- st_transform(source, st_crs(target))
  hit <- st_join(target, src[var], join = st_intersects, largest = TRUE)
  st_drop_geometry(hit)[[var]]
}

count_within <- function(target_centroids, points, radius_m) {
  pts <- st_transform(points, st_crs(target_centroids))
  buf <- st_buffer(target_centroids, radius_m)
  lengths(st_intersects(buf, pts))
}

dist_to_nearest_m <- function(target_centroids, points) {
  pts <- st_transform(points, st_crs(target_centroids))
  if (nrow(pts) == 0) return(rep(NA_real_, nrow(target_centroids)))
  nn <- st_nearest_feature(target_centroids, pts)
  as.numeric(st_distance(target_centroids, pts[nn,], by_element = TRUE))
}

# ---- centroids for distance/buffer math ----
centroids <- suppressWarnings(st_centroid(hex))

# ---- demographic + heat features (areal-weighted from tract) ----
acs <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  mutate(pct_poverty = pop_below_povertyE / pop_poverty_universeE,
         pct_no_veh  = hh_no_vehicleE / hh_totalE,
         pct_snap    = hh_snapE / hh_snap_universeE,
         pct_black   = pop_black_nhE / pop_totalE,
         pct_hisp    = pop_hispE     / pop_totalE,
         pop_density_per_km2 =
           pop_totalE / (as.numeric(st_area(geometry)) / 1e6))

acs_vars <- c("median_hh_incomeE","pct_poverty","pct_no_veh","pct_snap",
              "pct_black","pct_hisp","pop_density_per_km2")

acs_cell <- join_areal(hex, acs, acs_vars)

heat <- read_sf(file.path(sp, "heat_sensitivity_index.geojson")) |>
  mutate(across(c(HSEI, HSI, HEI, P_TREECOVER, P_IMPSURF, AIRTEMP_MEAN),
                ~ ifelse(.x <= -1000, NA_real_, .x)))
heat_vars <- c("HSEI","HSI","HEI","P_TREECOVER","P_IMPSURF","AIRTEMP_MEAN")
heat_cell <- join_areal(hex, heat, heat_vars)

canopy <- read_sf(file.path(sp, "tree_canopy_cbg_2020.geojson"))
canopy_vars <- c("UTC_PCT_11","UTC_PCT_15","UTCPCT1120","UTCPCT1520","UTCPCT0620","UHI")
canopy_cell <- join_areal(hex, canopy, canopy_vars) |>
  rename(canopy_pct_2011 = UTC_PCT_11,
         canopy_pct_2015 = UTC_PCT_15,
         canopy_change_11_20 = UTCPCT1120,
         canopy_change_15_20 = UTCPCT1520,
         canopy_change_06_20 = UTCPCT0620,
         uhi_idx = UHI)

# ---- ward + neighborhood cluster as categorical context ----
nb <- read_sf(file.path(sp, "neighborhood_clusters.geojson")) |> st_make_valid()
hex$ward         <- join_majority(hex, wards, "NAME")
hex$nbh_cluster  <- join_majority(hex, nb, "NBH_NAMES")

# ---- distance + count features for points ----
grocery  <- read_sf(file.path(sp, "grocery_stores.geojson"))    |> filter(!st_is_empty(geometry))
liquor_a <- read_sf(file.path(sp, "liquor_licenses.geojson"))   |> filter(!st_is_empty(geometry))
liquor_c <- read_sf(file.path(sp, "liquor_cancelled.geojson"))  |> filter(!st_is_empty(geometry))
metro    <- read_sf(file.path(sp, "metro_stations.geojson"))    |> filter(!st_is_empty(geometry))
bus      <- read_sf(file.path(sp, "metro_bus_stops.geojson"))   |> filter(!st_is_empty(geometry))
farmers  <- read_sf(file.path(sp, "farmers_markets.geojson"))   |> filter(!st_is_empty(geometry))
pharm    <- read_sf(file.path(sp, "pharmacies.geojson"))        |> filter(!st_is_empty(geometry))

dist_features <- tibble(
  d_grocery_m = dist_to_nearest_m(centroids, grocery),
  d_metro_m   = dist_to_nearest_m(centroids, metro),
  d_bus_m     = dist_to_nearest_m(centroids, bus),
  d_farmers_m = dist_to_nearest_m(centroids, farmers),
  d_pharm_m   = dist_to_nearest_m(centroids, pharm),
  d_liquor_active_m   = dist_to_nearest_m(centroids, liquor_a),
  d_liquor_cancelled_m = dist_to_nearest_m(centroids, liquor_c),
  n_grocery_500m   = count_within(centroids, grocery,  500),
  n_grocery_800m   = count_within(centroids, grocery,  800),
  n_liquor_500m    = count_within(centroids, liquor_a, 500),
  n_liquor_cancelled_500m = count_within(centroids, liquor_c, 500),
  n_metro_1km      = count_within(centroids, metro,   1000),
  n_bus_500m       = count_within(centroids, bus,      500)
) |>
  mutate(
    has_grocery_800m = n_grocery_800m > 0,
    has_metro_500m   = d_metro_m <= 500,
    has_bus_500m     = n_bus_500m > 0
  )

# ---- assemble ----
master <- bind_cols(
  hex |> st_drop_geometry(),
  acs_cell, heat_cell, canopy_cell, dist_features
) |>
  rename(median_hh_income = median_hh_incomeE)

dir.create(here("data","processed"), recursive = TRUE, showWarnings = FALSE)
write_csv(master, here("data","processed","hex_master_v0.csv"))

st_write(hex |> st_transform(4326),
         file.path(sp, "hex_grid_100m.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

# also write hex with all the joined features attached, for quick mapping
hex_full <- bind_cols(hex |> st_transform(4326), master |> select(-cell_id, -ward, -nbh_cluster))
st_write(hex_full,
         file.path(sp, "hex_grid_100m_features_v0.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

cat("\nMaster table: ", nrow(master), " cells x ", ncol(master), " columns\n", sep = "")
cat("Wrote:\n  data/processed/hex_master_v0.csv\n  data/spatial/hex_grid_100m.geojson\n  data/spatial/hex_grid_100m_features_v0.geojson\n")

# ---- preliminary diagnostics ----
cat("\n--- Coverage check ---\n")
master |>
  summarise(across(everything(),
                   list(pct_na = ~ round(100 * mean(is.na(.x)), 1)))) |>
  pivot_longer(everything(), names_to = "var", values_to = "pct_na") |>
  mutate(var = sub("_pct_na$","", var)) |>
  arrange(desc(pct_na)) |>
  print(n = Inf)

cat("\n--- Cells per ward ---\n")
master |> count(ward, sort = TRUE) |> print()

cat("\n--- Distance summary (metres) ---\n")
master |> select(starts_with("d_")) |>
  pivot_longer(everything()) |>
  group_by(name) |>
  summarise(min = min(value, na.rm=TRUE),
            med = median(value, na.rm=TRUE),
            mean = mean(value, na.rm=TRUE),
            max = max(value, na.rm=TRUE)) |>
  print()
