suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales)
})

sp <- here("data","spatial"); out <- here("output"); dir.create(out, showWarnings = FALSE)

# -------------------------------------------------------- load
nb       <- read_sf(file.path(sp, "neighborhood_clusters.geojson")) |>
  st_make_valid() |>
  mutate(cluster = NAME, neighborhoods = NBH_NAMES) |>
  select(cluster, neighborhoods)

acs      <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  st_make_valid() |>
  mutate(
    pct_poverty = pop_below_povertyE / pop_poverty_universeE,
    pct_no_veh  = hh_no_vehicleE / hh_totalE,
    pct_snap    = hh_snapE / hh_snap_universeE,
    pct_black   = pop_black_nhE / pop_totalE,
    pct_white   = pop_white_nhE / pop_totalE,
    pct_hisp    = pop_hispE / pop_totalE
  )

heat <- read_sf(file.path(sp, "heat_sensitivity_index.geojson")) |>
  st_drop_geometry() |>
  mutate(across(c(HSEI, P_TREECOVER, P_IMPSURF, AIRTEMP_MEAN, ASTHMA, OBESITY),
                ~ ifelse(.x <= -1000, NA_real_, .x))) |>
  transmute(GEOID = paste0("11001", TRACT),
            HSEI, AIRTEMP_MEAN, P_TREECOVER, P_IMPSURF, ASTHMA, OBESITY)

acs_h <- left_join(acs, heat, by = "GEOID")

grocery  <- read_sf(file.path(sp, "grocery_stores.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid()
liquor_a <- read_sf(file.path(sp, "liquor_licenses.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid()
liquor_c <- read_sf(file.path(sp, "liquor_cancelled.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid() |>
  mutate(cancel_date = as.Date(as.POSIXct(CANCELLATION_DATE/1000,
                                          origin="1970-01-01", tz="UTC")))
farmers  <- read_sf(file.path(sp, "farmers_markets.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid()
metro    <- read_sf(file.path(sp, "metro_stations.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid()
sr2025   <- read_sf(file.path(sp, "sr_311_2025.geojson")) |>
  filter(!st_is_empty(geometry)) |> st_make_valid()

# -------------------------------------------------------- area-weighted tract → cluster
nb_proj  <- st_transform(nb,  3857)
acs_proj <- st_transform(acs_h, 3857)

inter <- st_intersection(acs_proj, nb_proj) |>
  mutate(area_m2 = as.numeric(st_area(geometry))) |>
  st_drop_geometry()

acs_full_area <- acs_proj |>
  mutate(full_area_m2 = as.numeric(st_area(geometry))) |>
  st_drop_geometry() |>
  select(GEOID, full_area_m2)

inter <- inter |>
  left_join(acs_full_area, by = "GEOID") |>
  mutate(w_area = area_m2 / full_area_m2,
         w_pop  = w_area * pop_totalE)

agg <- inter |>
  group_by(cluster, neighborhoods) |>
  summarise(
    pop_est            = sum(w_pop, na.rm = TRUE),
    pct_poverty        = weighted.mean(pct_poverty, w_pop, na.rm = TRUE),
    pct_no_veh         = weighted.mean(pct_no_veh,  w_pop, na.rm = TRUE),
    pct_snap           = weighted.mean(pct_snap,    w_pop, na.rm = TRUE),
    pct_black          = weighted.mean(pct_black,   w_pop, na.rm = TRUE),
    pct_white          = weighted.mean(pct_white,   w_pop, na.rm = TRUE),
    median_income      = weighted.mean(median_hh_incomeE, w_pop, na.rm = TRUE),
    HSEI               = weighted.mean(HSEI, w_pop, na.rm = TRUE),
    air_temp_f         = weighted.mean(AIRTEMP_MEAN, w_area, na.rm = TRUE),
    tree_cover         = weighted.mean(P_TREECOVER,  w_area, na.rm = TRUE),
    impervious         = weighted.mean(P_IMPSURF,    w_area, na.rm = TRUE),
    asthma             = weighted.mean(ASTHMA,       w_pop, na.rm = TRUE),
    .groups = "drop"
  )

# -------------------------------------------------------- point counts per cluster
nb_4326 <- st_transform(nb, 4326)

pt_counts <- function(pts, name) {
  hits <- st_join(pts, nb_4326, join = st_within, left = FALSE) |>
    st_drop_geometry()
  hits |> count(cluster, name = name)
}

ct_grocery <- pt_counts(grocery,  "n_grocery")
ct_liq_a   <- pt_counts(liquor_a, "n_liquor_active")
ct_liq_c   <- pt_counts(liquor_c, "n_liquor_cancelled")
ct_farmers <- pt_counts(farmers,  "n_farmers")
ct_metro   <- pt_counts(metro,    "n_metro")

# 311 top complaints — rodent + sanitation per cluster
sr_hits <- st_join(sr2025, nb_4326, join = st_within, left = FALSE) |>
  st_drop_geometry()
service_col <- intersect(c("SERVICECODEDESCRIPTION","SERVICEORDERSTATUS",
                           "SERVICETYPECODEDESCRIPTION"), names(sr_hits))[1]
ct_rodent <- sr_hits |>
  filter(str_detect(toupper(.data[[service_col]] %||% ""),
                    "RODENT|RAT|VERMIN")) |>
  count(cluster, name = "n_rodent_311")
ct_trash  <- sr_hits |>
  filter(str_detect(toupper(.data[[service_col]] %||% ""),
                    "TRASH|SANITATION|ILLEGAL DUMP")) |>
  count(cluster, name = "n_trash_311")
ct_311_total <- sr_hits |> count(cluster, name = "n_311_total")

# distance from cluster centroid → nearest grocery
nb_c <- st_centroid(nb_4326)
nn <- st_nearest_feature(nb_c, grocery)
d  <- st_distance(nb_c, grocery[nn, ], by_element = TRUE)
ct_dist <- tibble(cluster = nb_4326$cluster,
                  km_to_grocery = as.numeric(d) / 1000)

# -------------------------------------------------------- assemble
profile <- agg |>
  left_join(ct_grocery,   by = "cluster") |>
  left_join(ct_liq_a,     by = "cluster") |>
  left_join(ct_liq_c,     by = "cluster") |>
  left_join(ct_farmers,   by = "cluster") |>
  left_join(ct_metro,     by = "cluster") |>
  left_join(ct_rodent,    by = "cluster") |>
  left_join(ct_trash,     by = "cluster") |>
  left_join(ct_311_total, by = "cluster") |>
  left_join(ct_dist,      by = "cluster") |>
  mutate(
    across(c(n_grocery, n_liquor_active, n_liquor_cancelled, n_farmers, n_metro,
             n_rodent_311, n_trash_311, n_311_total), ~ replace_na(.x, 0L)),
    grocery_per_10k    = n_grocery       / pmax(pop_est, 1) * 1e4,
    liquor_per_10k     = n_liquor_active / pmax(pop_est, 1) * 1e4,
    cancel_per_active  = ifelse(n_liquor_active > 0,
                                n_liquor_cancelled / n_liquor_active, NA),
    rodent_per_1k_pop  = n_rodent_311    / pmax(pop_est, 1) * 1000
  )

# -------------------------------------------------------- save
write_csv(profile, file.path(out, "neighborhood_profile.csv"))

profile_geo <- nb_4326 |>
  left_join(profile, by = c("cluster","neighborhoods"))
st_write(profile_geo, file.path(sp, "neighborhood_profile.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

# -------------------------------------------------------- story candidates
short_name <- function(x, n = 35) {
  s <- str_squish(x); ifelse(nchar(s) > n, paste0(substr(s, 1, n-1), "…"), s)
}
profile <- profile |> mutate(label = short_name(neighborhoods))

cat("\n\n================= STORY CANDIDATES =================\n")

# 1. Most-burdened: bottom-quartile income, top-quartile heat, no grocery within 1 km
burdened <- profile |>
  filter(median_income < quantile(median_income, 0.33, na.rm=TRUE),
         HSEI          > quantile(HSEI,          0.66, na.rm=TRUE),
         km_to_grocery > 1) |>
  arrange(desc(km_to_grocery))

cat("\n--- Most-burdened (low income + high heat + far from grocery) ---\n")
print(burdened |> select(label, pop_est, median_income, pct_poverty, HSEI,
                          km_to_grocery, n_grocery, tree_cover) |>
        mutate(across(where(is.numeric), ~ round(.x, 2))), n = Inf)

# 2. Restaurant-churn hotspots — most cancellations vs active
churn <- profile |>
  filter(n_liquor_active >= 30) |>
  arrange(desc(cancel_per_active)) |>
  head(10)
cat("\n--- Restaurant churn (top cancel/active ratio, ≥30 active licenses) ---\n")
print(churn |> select(label, pop_est, median_income, n_liquor_active,
                       n_liquor_cancelled, cancel_per_active) |>
        mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf)

# 3. Hottest neighborhoods overall
hot <- profile |> arrange(desc(HSEI)) |> head(10)
cat("\n--- Hottest (highest HSEI) ---\n")
print(hot |> select(label, pop_est, HSEI, air_temp_f, tree_cover, impervious,
                     pct_poverty) |>
        mutate(across(where(is.numeric), ~ round(.x, 2))), n = Inf)

# 4. Greenest poor neighborhoods (anomaly)
green_poor <- profile |>
  filter(median_income < median(median_income, na.rm=TRUE),
         tree_cover > median(tree_cover, na.rm=TRUE)) |>
  arrange(desc(tree_cover))
cat("\n--- Below-median income + above-median tree cover (anomaly) ---\n")
print(green_poor |> select(label, pop_est, median_income, tree_cover, HSEI,
                            n_grocery) |>
        mutate(across(where(is.numeric), ~ round(.x, 2))), n = Inf)

# 5. Highest 311 rodent rate
rodent <- profile |> filter(pop_est > 1500) |>
  arrange(desc(rodent_per_1k_pop)) |> head(8)
cat("\n--- Highest rodent-complaint rate per 1,000 residents ---\n")
print(rodent |> select(label, pop_est, n_rodent_311, rodent_per_1k_pop,
                        median_income, pct_poverty) |>
        mutate(across(where(is.numeric), ~ round(.x, 2))), n = Inf)

# 6. Federal-corridor candidates: high liquor density, downtown area, restaurant cancellations
fed_corridor <- profile |>
  filter(liquor_per_10k > quantile(liquor_per_10k, 0.66, na.rm=TRUE)) |>
  arrange(desc(n_liquor_cancelled)) |> head(8)
cat("\n--- Federal/restaurant corridor candidates (top liquor density) ---\n")
print(fed_corridor |> select(label, pop_est, median_income, n_liquor_active,
                              n_liquor_cancelled, cancel_per_active) |>
        mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf)

cat("\n\nWrote:\n  output/neighborhood_profile.csv\n",
    "  data/spatial/neighborhood_profile.geojson\n", sep="")
