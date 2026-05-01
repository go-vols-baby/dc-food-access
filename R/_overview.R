suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})

sp <- here("data", "spatial"); rw <- here("data", "raw")

files <- list.files(sp, pattern = "\\.geojson$", full.names = TRUE)
sizes <- file.info(files)$size

read_summary <- function(f) {
  d <- try(read_sf(f), silent = TRUE)
  if (inherits(d, "try-error")) return(tibble(file = basename(f), n = NA, geom = NA))
  tibble(file = basename(f), n = nrow(d),
         geom = as.character(unique(st_geometry_type(d, by_geometry = FALSE))[1]))
}
geo_summary <- map_dfr(files, read_summary) |>
  mutate(size_mb = round(sizes / 1e6, 2))

cat("\n================ DC FOOD ACCESS — DATA OVERVIEW ================\n\n")
cat("SPATIAL LAYERS\n")
print(geo_summary, n = Inf)

cat("\nRAW (non-spatial) FILES\n")
raw_files <- list.files(rw, full.names = TRUE)
print(tibble(file = basename(raw_files),
             size_mb = round(file.info(raw_files)$size / 1e6, 2)))

cat("\n--- ACS TRACT highlights (DC) ---\n")
acs <- read_sf(file.path(sp, "acs_tract_2023.geojson"))
acs_clean <- acs |>
  st_drop_geometry() |>
  transmute(
    GEOID,
    median_income = median_hh_incomeE,
    pct_poverty   = pop_below_povertyE / pop_poverty_universeE,
    pct_no_veh    = hh_no_vehicleE / hh_totalE,
    pct_snap      = hh_snapE / hh_snap_universeE,
    pct_black_nh  = pop_black_nhE / pop_totalE
  )
acs_clean |>
  summarise(across(median_income:pct_black_nh,
                   list(min = ~min(.x, na.rm=TRUE),
                        med = ~median(.x, na.rm=TRUE),
                        max = ~max(.x, na.rm=TRUE)))) |>
  pivot_longer(everything()) |>
  separate(name, c("var","stat"), sep = "_(?=[^_]+$)") |>
  pivot_wider(names_from = stat, values_from = value) |>
  print()

cat("\n--- GROCERY: top wards by store count ---\n")
g <- read_sf(file.path(sp, "grocery_stores.geojson"))
ward_col <- grep("^WARD", names(g), value = TRUE, ignore.case = TRUE)[1]
if (!is.na(ward_col)) {
  print(g |> st_drop_geometry() |> count(.data[[ward_col]], sort = TRUE))
} else {
  cat("grocery cols:", paste(names(g), collapse=", "), "\n")
}

cat("\n--- LIQUOR LICENSE class counts ---\n")
l <- read_sf(file.path(sp, "liquor_licenses.geojson"))
nm <- intersect(c("CLASS","TYPE","LICENSECLASS","LICENSE_CLASS"), names(l))
if (length(nm)) print(l |> st_drop_geometry() |> count(.data[[nm[1]]], sort = TRUE) |> head(15))

cat("\n--- LIQUOR LICENSES CANCELLED — by year ---\n")
lc <- read_sf(file.path(sp, "liquor_cancelled.geojson"))
date_col <- intersect(c("EFFECTIVE_DATE","CANCELLATION_DATE","CANCEL_DATE","STATUS_DATE","ISSUE_DATE"), names(lc))
if (length(date_col)) {
  lc |> st_drop_geometry() |>
    mutate(yr = lubridate::year(as.Date(.data[[date_col[1]]]))) |>
    count(yr) |> arrange(yr) |> print()
} else { cat("date column not found, names:\n"); print(names(lc)) }

cat("\n--- 311 SERVICE REQUESTS 2025 — top service codes ---\n")
sr <- read_sf(file.path(sp, "sr_311_2025.geojson"))
nm <- intersect(c("SERVICECODEDESCRIPTION","SERVICE_CODE_DESCRIPTION","SERVICEORDERSTATUS"), names(sr))
if (length(nm)) print(sr |> st_drop_geometry() |> count(.data[[nm[1]]], sort = TRUE) |> head(15))

cat("\n--- TREE CANOPY (CBG 2020) ---\n")
tc <- read_sf(file.path(sp, "tree_canopy_cbg_2020.geojson"))
cat("columns:", paste(names(tc), collapse=", "), "\n")
canopy_col <- grep("CANOPY|UTC|PERCENT", names(tc), ignore.case = TRUE, value = TRUE)
if (length(canopy_col)) {
  print(summary(tc[[canopy_col[1]]]))
}
