# Two small pulls needed for the river-mask and neighborhood-overlay
# cartographic style: DC water bodies + neighborhood / cluster polygons
# we can label.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(jsonlite); library(here)
})

sp <- here("data","spatial")
fetch_arcgis <- function(url, out_path) {
  if (file.exists(out_path)) { message("skip: ", basename(out_path)); return() }
  total <- fromJSON(paste0(url, "/query?where=1%3D1&returnCountOnly=true&f=json"))$count
  message(basename(out_path), " - ", total, " features")
  q <- sprintf("%s/query?where=1%%3D1&outFields=*&outSR=4326&f=geojson&resultOffset=0&resultRecordCount=%d",
                url, max(total, 1))
  tf <- tempfile(fileext = ".geojson")
  download.file(q, tf, mode = "wb", quiet = TRUE)
  out <- st_read(tf, quiet = TRUE); unlink(tf)
  st_write(out, out_path, delete_dsn = TRUE, quiet = TRUE)
}

# DC water bodies (rivers, ponds, reservoirs)
fetch_arcgis(
  "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/Environment_Water_WebMercator/MapServer/24",
  file.path(sp, "waterbodies.geojson")
)
fetch_arcgis(
  "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/Environment_Water_WebMercator/MapServer/13",
  file.path(sp, "hydrography.geojson")
)

# DC neighborhood polygons - try a few candidate layers
for (layer in c(17, 18, 35)) {
  out <- file.path(sp, sprintf("neighborhoods_%d.geojson", layer))
  try(fetch_arcgis(
    sprintf("https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/Administrative_Other_Boundaries_WebMercator/MapServer/%d", layer),
    out
  ), silent = TRUE)
}

cat("\nDone.\n")
list.files(sp, pattern = "water|neighborhood", full.names = FALSE)
