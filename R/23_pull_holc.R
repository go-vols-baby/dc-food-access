# HOLC 1937 redlining polygons for Washington DC, from the Mapping Inequality
# project at the University of Richmond Digital Scholarship Lab.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})

source(here("R","_paths.R"))
sp <- here("data","spatial")
out_path <- file.path(sp, "holc_dc_1937.geojson")

if (file.exists(out_path)) {
  message("HOLC already on disk: ", out_path); quit(save = "no")
}

# Mapping Inequality publishes a single nationwide GeoJSON. We'll pull it,
# filter to DC, and discard the rest.
url <- "https://dsl.richmond.edu/panorama/redlining/static/mappinginequality.json"
tmp <- tempfile(fileext = ".geojson")
download.file(url, tmp, mode = "wb", quiet = FALSE)

all <- sf::read_sf(tmp)
unlink(tmp)

dc_holc <- all |>
  filter(str_detect(state, "^DC$") |
         str_detect(city,  regex("Washington", ignore_case = TRUE))) |>
  st_make_valid() |>
  st_transform(4326)

st_write(dc_holc, out_path, delete_dsn = TRUE, quiet = TRUE)

cat("HOLC DC polygons: ", nrow(dc_holc), "\n",
    "Grade counts:\n", sep = "")
dc_holc |> st_drop_geometry() |> count(grade) |> print()

cat("\nWrote ", out_path, "\n", sep = "")
