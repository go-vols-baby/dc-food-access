# Merge elevation features into the hex master table → v1.

suppressPackageStartupMessages({
  library(tidyverse); library(here); library(sf)
})

pr <- here("data","processed"); sp <- here("data","spatial")

m   <- read_csv(file.path(pr, "hex_master_v0.csv"), show_col_types = FALSE)
elv <- read_csv(file.path(pr, "hex_elevation.csv"), show_col_types = FALSE)

m1 <- m |> left_join(elv, by = "cell_id")
write_csv(m1, file.path(pr, "hex_master_v1.csv"))

# also write the features-attached geojson for mapping
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))
hex_full <- hex |> left_join(m1, by = "cell_id")
st_write(hex_full, file.path(sp, "hex_grid_100m_features_v1.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

cat("Master v1: ", nrow(m1), " cells x ", ncol(m1), " columns\n", sep = "")
cat("Elevation:  min ", round(min(m1$elev_m, na.rm = TRUE), 1),
    " m, median ", round(median(m1$elev_m, na.rm = TRUE), 1),
    " m, max ", round(max(m1$elev_m, na.rm = TRUE), 1), " m\n", sep = "")
cat("Slope:      median ", round(median(m1$slope_deg, na.rm = TRUE), 2),
    "°, 95th pct ", round(quantile(m1$slope_deg, 0.95, na.rm = TRUE), 2), "°\n", sep = "")
