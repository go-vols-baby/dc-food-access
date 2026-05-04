# NLCD annual impervious surface for DC, 2001-2024. Uses the FedData
# package which clips the national mosaic to our AOI.

suppressPackageStartupMessages({
  for (p in c("FedData")) if (!p %in% rownames(installed.packages()))
    install.packages(p, repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(terra); library(here); library(FedData)
  library(exactextractr)
})

source(here("R","_paths.R"))
sp <- here("data","spatial"); pr <- here("data","processed")
dir.create(file.path(sp,"nlcd"), recursive = TRUE, showWarnings = FALSE)

dc_aoi <- read_sf(file.path(sp, "wards_2022.geojson")) |>
  st_union() |> st_make_valid() |> st_transform(4326) |>
  st_sf(geometry = _) |> mutate(id = 1)

epochs <- c(2001, 2006, 2011, 2016, 2019, 2021)

hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |>
  st_transform(5070)  # NLCD's native CRS (EPSG:5070 Albers)

# FedData writes its own filenames. We accept whatever it returns and
# extract values directly from the SpatRaster.
panel <- list()
for (yr in epochs) {
  cat("Pulling NLCD impervious ", yr, "...\n", sep = "")
  r <- tryCatch(
    FedData::get_nlcd(template = dc_aoi, label = sprintf("dc_%d", yr),
                       year = yr, dataset = "impervious",
                       force.redo = FALSE, extraction.dir = file.path(sp,"nlcd")),
    error = function(e) { message("  fail: ", e$message); NULL })
  if (is.null(r)) next

  # FedData returns either a SpatRaster (terra) or a RasterLayer (raster).
  # Coerce to terra and align CRS to hex if needed.
  rt <- if (inherits(r, "SpatRaster")) r else terra::rast(r)
  vals <- exactextractr::exact_extract(rt, st_transform(hex, sf::st_crs(rt)$wkt),
                                        fun = "mean", progress = FALSE)
  panel[[as.character(yr)]] <- tibble(cell_id = hex$cell_id,
                                       year = yr,
                                       imperv_pct = vals)
}

panel_df <- bind_rows(panel)
write_csv(panel_df, file.path(pr, "nlcd_imperv_panel.csv"))

cat("\n--- NLCD impervious panel ---\n")
print(panel_df |>
        group_by(year) |>
        summarise(n = sum(!is.na(imperv_pct)),
                  median = round(median(imperv_pct, na.rm = TRUE), 1),
                  mean = round(mean(imperv_pct, na.rm = TRUE), 1),
                  cells_over_50pct = sum(imperv_pct > 50, na.rm = TRUE)))
cat("\nWrote ", file.path(pr, "nlcd_imperv_panel.csv"), "\n", sep = "")
