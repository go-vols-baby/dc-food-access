suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(jsonlite); library(here)
})

sp <- here("data","spatial")
base <- "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/Administrative_Other_Boundaries_WebMercator/MapServer"

fetch_arcgis_geojson <- function(layer_id, out_path) {
  if (file.exists(out_path)) { message("skip: ", basename(out_path)); return() }
  url <- sprintf("%s/%d", base, layer_id)
  total <- fromJSON(paste0(url, "/query?where=1%3D1&returnCountOnly=true&f=json"))$count
  message(basename(out_path), " — ", total, " features")
  q <- paste0(url, "/query?where=1%3D1&outFields=*&outSR=4326&f=geojson")
  tf <- tempfile(fileext = ".geojson")
  download.file(q, tf, mode = "wb", quiet = TRUE)
  st_read(tf, quiet = TRUE) |> st_write(out_path, delete_dsn = TRUE, quiet = TRUE)
  unlink(tf)
}

fetch_arcgis_geojson(17, file.path(sp, "neighborhood_clusters.geojson"))

n <- read_sf(file.path(sp, "neighborhood_clusters.geojson"))
cat("\nNeighborhood clusters:", nrow(n), "\n")
print(head(st_drop_geometry(n), 3))
cat("\ncolumns:", paste(names(n), collapse=", "), "\n")
