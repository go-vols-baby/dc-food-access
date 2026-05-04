# Build a long-format cell x year panel from everything we already have.
# One row per (cell_id, year) for years where any time-varying feature is
# observed. Sparse columns where a feature isn't measured in that year.

suppressPackageStartupMessages({
  library(tidyverse); library(here); library(sf)
})

sp <- here("data","spatial"); pr <- here("data","processed")
m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)

# ---- canopy panel from snapshot columns -----------------------------------
canopy <- m |> select(cell_id, canopy_pct_2011, canopy_pct_2015) |>
  pivot_longer(starts_with("canopy_pct_"),
               names_to = "year", names_prefix = "canopy_pct_",
               values_to = "canopy_pct") |>
  mutate(year = as.integer(year))

# ---- historical race panel (1940 + 1970 from blocks; 2000-2020 from tracts) ---
hist_race <- m |> select(cell_id,
                          `1940` = pct_nonwhite_1940,
                          `1970` = pct_nonwhite_1970) |>
  pivot_longer(-cell_id, names_to = "year", values_to = "pct_nonwhite") |>
  mutate(year = as.integer(year))

# pull decennial 2000-2020 to hex via spatial-largest-overlap
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(4326)
attach_decennial <- function(yr) {
  pth <- file.path(sp, sprintf("decennial_%d.geojson", yr))
  if (!file.exists(pth)) return(NULL)
  d <- read_sf(pth)
  joined <- st_join(hex |> select(cell_id), d |> select(pct_black_alone, pct_white_alone, pct_hispanic),
                     join = st_intersects, largest = TRUE)
  st_drop_geometry(joined) |> mutate(year = yr) |>
    rename(pct_black = pct_black_alone, pct_white = pct_white_alone)
}
dec <- bind_rows(map(c(2000, 2010, 2020), attach_decennial))
hist_race_modern <- dec |>
  transmute(cell_id, year, pct_nonwhite = 100 - pct_white)

race_panel <- bind_rows(hist_race, hist_race_modern) |> distinct(cell_id, year, .keep_all = TRUE)

# ---- impervious panel from NLCD -------------------------------------------
imperv <- read_csv(file.path(pr, "nlcd_imperv_panel.csv"),
                   show_col_types = FALSE)

# ---- PRISM annual rainfall per tract → per cell ---------------------------
prism_annual <- read_csv(here("data","raw","prism_tract_annual_ppt.csv"),
                          show_col_types = FALSE)
acs_tract <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  select(GEOID) |> st_transform(4326)
hex_tract <- st_join(hex |> select(cell_id), acs_tract, join = st_within,
                      largest = TRUE) |>
  st_drop_geometry()
prism_panel <- hex_tract |>
  mutate(GEOID = as.character(GEOID)) |>
  inner_join(prism_annual |> mutate(GEOID = as.character(GEOID)),
              by = "GEOID", relationship = "many-to-many") |>
  transmute(cell_id, year = yr, ppt_in_total)

# ---- NOAA citywide annual climate (broadcast same to every cell) ----------
noaa <- read_csv(here("data","raw","noaa_dc_annual.csv"),
                 show_col_types = FALSE) |>
  filter(name == "Reagan National (DCA)", n_obs > 350) |>
  transmute(year = yr,
            tmax_f_mean,
            days_over_90,
            days_over_95,
            prcp_in_total_dca = prcp_in_total)
noaa_panel <- crossing(cell_id = m$cell_id, year = noaa$year) |>
  left_join(noaa, by = "year")

# ---- merge into long panel ------------------------------------------------
panel <- canopy |>
  full_join(race_panel,  by = c("cell_id","year")) |>
  full_join(imperv,       by = c("cell_id","year")) |>
  full_join(prism_panel,  by = c("cell_id","year")) |>
  full_join(noaa_panel,   by = c("cell_id","year")) |>
  arrange(cell_id, year)

write_csv(panel, file.path(pr, "hex_panel_long.csv"))

cat("Panel rows: ", nrow(panel), "\n", sep = "")
cat("Year coverage: ", min(panel$year), "-", max(panel$year), "\n", sep = "")
cat("\nObservations per variable:\n")
panel |> summarise(across(everything(), ~ sum(!is.na(.x)))) |>
  pivot_longer(everything()) |> arrange(desc(value)) |> print(n = 20)
