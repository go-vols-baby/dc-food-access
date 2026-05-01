suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales)
})

sp <- here("data","spatial"); out <- here("output")
dir.create(out, showWarnings = FALSE)

acs     <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  mutate(
    pct_poverty = pop_below_povertyE / pop_poverty_universeE,
    pct_no_veh  = hh_no_vehicleE / hh_totalE,
    pct_snap    = hh_snapE / hh_snap_universeE,
    pct_black   = pop_black_nhE / pop_totalE
  )
heat    <- read_sf(file.path(sp, "heat_sensitivity_index.geojson")) |>
  st_drop_geometry() |>
  mutate(across(c(HSEI, HSI, HEI, P_TREECOVER, P_IMPSURF, AIRTEMP_MEAN,
                  ASTHMA, CHD, OBESITY),
                ~ ifelse(.x <= -1000, NA_real_, .x))) |>
  transmute(GEOID = paste0("11001", TRACT), HSEI, HSI, HEI,
            P_TREECOVER, P_IMPSURF, AIRTEMP_MEAN,
            ASTHMA, CHD, OBESITY)

grocery <- read_sf(file.path(sp, "grocery_stores.geojson")) |>
  filter(!st_is_empty(geometry)) |>
  st_make_valid()

# distance from tract centroid → nearest grocery (km)
acs_c <- st_centroid(acs)
nn <- st_nearest_feature(acs_c, grocery)
d <- st_distance(acs_c, grocery[nn, ], by_element = TRUE)
acs$dist_grocery_km <- as.numeric(d) / 1000

# Walk-time-equivalent: > 20 min @ 5 km/h ≈ > 1.67 km
acs$slow_walk_grocery <- acs$dist_grocery_km > 1.67

# Join heat
joined <- acs |>
  left_join(heat, by = "GEOID")

# z-score helper (higher = worse)
z01 <- function(x) {
  r <- range(x, na.rm = TRUE)
  if (diff(r) == 0) return(rep(0.5, length(x)))
  (x - r[1]) / diff(r)
}

joined <- joined |>
  mutate(
    score_heat   = z01(HSEI),
    score_pov    = z01(pct_poverty),
    score_food   = z01(dist_grocery_km),
    score_noveh  = z01(pct_no_veh),
    burden = (score_heat + score_pov + score_food + score_noveh) / 4
  )

# write out for the explorer to consume
joined |>
  st_transform(4326) |>
  st_write(file.path(sp, "tract_composite.geojson"),
           delete_dsn = TRUE, quiet = TRUE)

# top 10 most-burdened tracts
top <- joined |>
  st_drop_geometry() |>
  arrange(desc(burden)) |>
  head(10) |>
  transmute(GEOID,
            burden = round(burden, 3),
            heat = round(score_heat, 2),
            poverty = round(score_pov, 2),
            food_dist_km = round(dist_grocery_km, 2),
            no_vehicle_pct = round(pct_no_veh * 100, 1),
            HSEI = round(HSEI, 2),
            airtemp = round(AIRTEMP_MEAN, 1),
            tree_pct = round(P_TREECOVER, 1),
            imperv_pct = round(P_IMPSURF, 1))
cat("--- Top 10 most-burdened tracts (heat + poverty + food + no-vehicle) ---\n")
print(top, n = Inf)

write_csv(joined |> st_drop_geometry(),
          file.path(out, "composite_table.csv"))

# Composite map (static png)
library(ggplot2)
p_burden <- ggplot(joined) +
  geom_sf(aes(fill = burden), color = "white", linewidth = 0.1) +
  scale_fill_viridis_c(option = "inferno", direction = -1,
                       name = "Burden\n(0–1)", na.value = "grey85") +
  labs(title = "Composite burden — heat × poverty × food distance × no-vehicle",
       subtitle = "Per DC census tract (ACS 2023 + DC Heat Sensitivity 2018 + grocery distance).",
       caption = "Scores normalized 0–1, equally weighted, then averaged.") +
  theme_void(base_size = 11) +
  theme(plot.title.position = "plot",
        legend.position = "right")
ggsave(file.path(out, "composite_burden_map.png"),
       p_burden, width = 9, height = 8, dpi = 150, bg = "white")

# Bivariate-like scatter
p_scatter <- joined |>
  st_drop_geometry() |>
  filter(!is.na(HSEI), !is.na(pct_poverty), !is.na(dist_grocery_km)) |>
  ggplot(aes(pct_poverty, HSEI, size = dist_grocery_km, color = pct_no_veh)) +
  geom_point(alpha = 0.75) +
  scale_color_viridis_c(option = "plasma", labels = percent_format(),
                        name = "% no\nvehicle") +
  scale_size_continuous(name = "km to nearest\ngrocery") +
  scale_x_continuous(labels = percent_format()) +
  labs(title = "Heat sensitivity vs poverty per tract",
       subtitle = "Bubble = distance to nearest grocery. Color = % households without vehicle.",
       x = "% in poverty", y = "Heat Sensitivity Exposure Index (HSEI)") +
  theme_minimal(base_size = 11) +
  theme(plot.title.position = "plot")
ggsave(file.path(out, "composite_scatter.png"),
       p_scatter, width = 10, height = 6.5, dpi = 150, bg = "white")

cat("\nWrote:\n  data/spatial/tract_composite.geojson\n",
    "  output/composite_burden_map.png\n",
    "  output/composite_scatter.png\n",
    "  output/composite_table.csv\n", sep = "")
