library(tidyverse)
library(sf)
library(jsonlite)
library(here)

raw_dir <- here("data", "raw")
spatial_dir <- here("data", "spatial")
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(spatial_dir, recursive = TRUE, showWarnings = FALSE)

base <- "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA"

dc_layers <- tribble(
  ~name,                ~service,                                       ~layer,
  "grocery_stores",     "Business_Goods_and_Service_WebMercator",       4,
  "farmers_markets",    "Business_Goods_and_Service_WebMercator",       2,
  "pharmacies",         "Business_Goods_and_Service_WebMercator",       9,
  "gas_stations",       "Business_Goods_and_Service_WebMercator",       3,
  "liquor_licenses",    "Business_Licensing_and_Grants_WebMercator",    5,
  "liquor_cancelled",   "Business_Licensing_and_Grants_WebMercator",    42,
  "wards_2022",         "Administrative_Other_Boundaries_WebMercator",  53,
  "metro_stations",     "Transportation_Rail_Bus_WebMercator",          51,
  "metro_bus_stops",    "Transportation_Rail_Bus_WebMercator",          53,
  "tree_canopy_cbg_2020","Urban_Tree_Canopy",                           2,
  "sr_311_2025",        "ServiceRequests",                              18,
  "sr_311_2024",        "ServiceRequests",                              16
)

fetch_arcgis <- function(service, layer, out_path, page_size = 2000) {
  if (file.exists(out_path)) {
    message("skip (exists): ", basename(out_path)); return(invisible(NULL))
  }
  url <- sprintf("%s/%s/MapServer/%s", base, service, layer)
  cnt <- fromJSON(paste0(url, "/query?where=1%3D1&returnCountOnly=true&f=json"))
  total <- cnt$count %||% 0
  if (length(total) == 0 || is.na(total) || total == 0) {
    message("WARN no features: ", basename(out_path)); return(invisible(NULL))
  }
  message(basename(out_path), " — ", total, " features")
  offsets <- seq(0, total - 1, by = page_size)
  feats <- map(offsets, function(off) {
    q <- sprintf("%s/query?where=1%%3D1&outFields=*&outSR=4326&f=geojson&resultOffset=%d&resultRecordCount=%d",
                 url, off, page_size)
    tf <- tempfile(fileext = ".geojson")
    download.file(q, tf, mode = "wb", quiet = TRUE)
    out <- st_read(tf, quiet = TRUE)
    unlink(tf); out
  })
  out <- bind_rows(feats) |>
    select(-starts_with("REP_"))   # council-member contact fields on the wards layer
  st_write(out, out_path, delete_dsn = TRUE, quiet = TRUE)
  invisible(out)
}

pwalk(dc_layers, function(name, service, layer) {
  fetch_arcgis(service, layer, file.path(spatial_dir, paste0(name, ".geojson")))
})

message("DC Open Data pull complete.")
