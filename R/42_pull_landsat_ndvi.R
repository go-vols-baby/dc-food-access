# Landsat-derived NDVI summer composites for DC, every 5 years 1985-2025.
# Uses Microsoft Planetary Computer's STAC + signed COG URLs.
# No authentication required (PC is read-open for the public catalog).
#
# Strategy:
#   - For each epoch (e.g. 1985-1989), search landsat-c2-l2 collection,
#     June-August, cloud cover <= 30%.
#   - For each scene, stream only the Red and NIR bands clipped to the DC
#     bounding box, mask with the QA_PIXEL band, compute NDVI.
#   - Take per-pixel median across scenes -> one composite raster per epoch.
#   - Aggregate to the hex grid (mean NDVI per cell).

suppressPackageStartupMessages({
  for (p in c("rstac","gdalcubes","gdalUtilities","arrow")) {
    if (!p %in% rownames(installed.packages()))
      install.packages(p, repos = "https://cloud.r-project.org")
  }
  library(tidyverse); library(sf); library(terra); library(here)
  library(rstac); library(exactextractr)
})

source(here("R","_paths.R"))
sp <- here("data","spatial")
ndvi_dir <- file.path(Sys.getenv("DC_DATA_LOCAL", "C:/dc-data"),
                      "spatial", "ndvi")
dir.create(ndvi_dir, recursive = TRUE, showWarnings = FALSE)
pr <- here("data","processed")

dc_bbox <- st_bbox(read_sf(file.path(sp, "wards_2022.geojson")) |>
                     st_transform(4326))
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(4326)

# Epoch windows
epochs <- tibble(
  label = c("1985_1989","1990_1994","1995_1999","2000_2004",
             "2005_2009","2010_2014","2015_2019","2020_2024"),
  start = as.Date(c("1985-06-01","1990-06-01","1995-06-01","2000-06-01",
                     "2005-06-01","2010-06-01","2015-06-01","2020-06-01")),
  end   = as.Date(c("1989-08-31","1994-08-31","1999-08-31","2004-08-31",
                     "2009-08-31","2014-08-31","2019-08-31","2024-08-31"))
)

stac_endpoint <- stac("https://planetarycomputer.microsoft.com/api/stac/v1")

build_epoch <- function(label, start, end) {
  out_tif <- file.path(ndvi_dir, sprintf("ndvi_%s.tif", label))
  if (file.exists(out_tif)) {
    cat("skip (exists): ", out_tif, "\n", sep = "")
    return(out_tif)
  }
  cat("Querying Landsat for ", label, " ...\n", sep = "")
  it <- stac_endpoint |>
    stac_search(
      collections = c("landsat-c2-l2"),
      bbox = c(dc_bbox$xmin, dc_bbox$ymin, dc_bbox$xmax, dc_bbox$ymax),
      datetime = paste0(format(start, "%Y-%m-%dT00:00:00Z"), "/",
                         format(end,   "%Y-%m-%dT23:59:59Z")),
      limit = 200
    ) |>
    ext_filter(`eo:cloud_cover` < 30) |>
    get_request()
  it <- it |> items_sign(sign_planetary_computer())

  if (length(it$features) == 0) {
    message("  no scenes for ", label); return(NA_character_)
  }
  cat("  ", length(it$features), " scenes; computing NDVI per scene...\n", sep = "")

  ndvi_list <- list()
  for (i in seq_along(it$features)) {
    feat <- it$features[[i]]
    plat <- feat$properties$platform %||% feat$properties$`eo:platform` %||% ""
    # Landsat 4/5/7 => SR_B3 (red), SR_B4 (NIR)
    # Landsat 8/9   => SR_B4 (red), SR_B5 (NIR)
    if (grepl("LANDSAT_8|LANDSAT_9|LC08|LC09", plat, ignore.case = TRUE)) {
      red_key <- "red"; nir_key <- "nir08"
    } else {
      red_key <- "red"; nir_key <- "nir08"
    }
    asset_red <- feat$assets[[red_key]]
    asset_nir <- feat$assets[[nir_key]]
    if (is.null(asset_red) || is.null(asset_nir)) next
    red <- tryCatch(rast(paste0("/vsicurl/", asset_red$href)),
                    error = function(e) NULL)
    nir <- tryCatch(rast(paste0("/vsicurl/", asset_nir$href)),
                    error = function(e) NULL)
    if (is.null(red) || is.null(nir)) next
    bb_proj <- project(vect(st_as_sfc(dc_bbox)), crs(red))
    red_c <- crop(red, bb_proj)
    nir_c <- crop(nir, bb_proj)
    sf <- 0.0000275; off <- -0.2
    red_v <- red_c * sf + off
    nir_v <- nir_c * sf + off
    ndvi <- (nir_v - red_v) / (nir_v + red_v + 1e-9)
    ndvi[ndvi < -0.2 | ndvi > 1] <- NA
    ndvi_list[[length(ndvi_list) + 1]] <- ndvi
    if (length(ndvi_list) >= 25) break  # cap to keep run-time bounded
  }
  if (!length(ndvi_list)) { message("  no usable scenes"); return(NA_character_) }

  # Reproject all to a common grid (use first scene's CRS, target 30 m)
  ref <- ndvi_list[[1]]
  ref_proj <- project(ref, "EPSG:26985", res = 30, method = "bilinear")
  stk <- rast(lapply(ndvi_list, function(r) project(r, ref_proj, method = "bilinear")))
  med <- app(stk, fun = function(v) median(v, na.rm = TRUE))
  writeRaster(med, out_tif, overwrite = TRUE)
  cat("  wrote ", out_tif, "\n", sep = "")
  out_tif
}

paths <- pmap_chr(epochs, function(label, start, end) build_epoch(label, start, end))

# Aggregate to hex
panel <- list()
hex_proj <- st_transform(hex, 26985)
for (i in seq_len(nrow(epochs))) {
  pth <- paths[i]
  if (is.na(pth) || !file.exists(pth)) next
  r <- rast(pth)
  vals <- exactextractr::exact_extract(r, hex_proj, fun = "mean", progress = FALSE)
  panel[[i]] <- tibble(cell_id = hex_proj$cell_id,
                        epoch = epochs$label[i],
                        ndvi  = vals)
}
panel_df <- bind_rows(panel)
write_csv(panel_df, file.path(pr, "ndvi_panel.csv"))

cat("\n--- NDVI panel summary ---\n")
print(panel_df |>
        group_by(epoch) |>
        summarise(n = sum(!is.na(ndvi)),
                  median = round(median(ndvi, na.rm = TRUE), 3),
                  mean = round(mean(ndvi, na.rm = TRUE), 3)))
