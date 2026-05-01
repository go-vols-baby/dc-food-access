suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(jsonlite); library(here)
})

sp <- here("data","spatial"); dir.create(sp, recursive=TRUE, showWarnings=FALSE)

fetch_arcgis_geojson <- function(url, out_path, page = 2000) {
  if (file.exists(out_path)) { message("skip: ", basename(out_path)); return() }
  total <- fromJSON(paste0(url, "/query?where=1%3D1&returnCountOnly=true&f=json"))$count
  message(basename(out_path), " — ", total, " features")
  offsets <- seq(0, max(total - 1, 0), by = page)
  parts <- map(offsets, function(off) {
    q <- sprintf("%s/query?where=1%%3D1&outFields=*&outSR=4326&f=geojson&resultOffset=%d&resultRecordCount=%d",
                 url, off, page)
    tf <- tempfile(fileext = ".geojson")
    download.file(q, tf, mode = "wb", quiet = TRUE)
    out <- st_read(tf, quiet = TRUE); unlink(tf); out
  })
  bind_rows(parts) |> st_write(out_path, delete_dsn = TRUE, quiet = TRUE)
}

base <- "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA"

# DC Heat Sensitivity Exposure Index (tract-level composite)
fetch_arcgis_geojson(
  paste0(base, "/Health_WebMercator/MapServer/32"),
  file.path(sp, "heat_sensitivity_index.geojson")
)

# Impervious surface — try multiple candidate layers
candidates <- c("/Environment_Stormwater_Management_WebMercator/MapServer/74",
                "/Environment_Stormwater_Management_WebMercator/MapServer/50",
                "/Environment_Stormwater_Management_WebMercator/MapServer/15")
for (i in seq_along(candidates)) {
  out <- file.path(sp, sprintf("impervious_%d.geojson", i))
  try(fetch_arcgis_geojson(paste0(base, candidates[i]), out), silent = TRUE)
}

message("\nClimate layers pull done.")
