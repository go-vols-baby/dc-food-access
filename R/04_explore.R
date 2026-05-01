library(tidyverse)
library(sf)
library(leaflet)
library(here)

sp <- here("data", "spatial")

wards    <- read_sf(file.path(sp, "wards_2022.geojson"))
acs_t    <- read_sf(file.path(sp, "acs_tract_2023.geojson"))
acs_bg   <- read_sf(file.path(sp, "acs_blockgroup_2023.geojson"))
grocery  <- read_sf(file.path(sp, "grocery_stores.geojson"))
liquor   <- read_sf(file.path(sp, "liquor_licenses.geojson"))
farmers  <- read_sf(file.path(sp, "farmers_markets.geojson"))
metro    <- read_sf(file.path(sp, "metro_stations.geojson"))
canopy   <- read_sf(file.path(sp, "tree_canopy_cbg_2020.geojson"))

acs_t <- acs_t |>
  mutate(
    pct_poverty = pop_below_povertyE / pop_poverty_universeE,
    pct_no_veh  = hh_no_vehicleE / hh_totalE,
    pct_snap    = hh_snapE / hh_snap_universeE,
    pct_black   = pop_black_nhE / pop_totalE
  )

inc_pal  <- colorNumeric("viridis", acs_t$median_hh_incomeE, na.color = "#cccccc")
pov_pal  <- colorNumeric("magma", acs_t$pct_poverty, na.color = "#cccccc")

m <- leaflet() |>
  addProviderTiles("CartoDB.Positron") |>
  addPolygons(data = acs_t, fillColor = ~inc_pal(median_hh_incomeE),
              fillOpacity = 0.7, weight = 0.4, color = "white",
              group = "Median HH Income",
              popup = ~paste0("Tract ", GEOID, "<br>$",
                              format(median_hh_incomeE, big.mark = ","))) |>
  addPolygons(data = acs_t, fillColor = ~pov_pal(pct_poverty),
              fillOpacity = 0.7, weight = 0.4, color = "white",
              group = "% Poverty") |>
  addPolygons(data = wards, fill = FALSE, color = "black", weight = 1.5,
              group = "Wards") |>
  addCircleMarkers(data = grocery, radius = 5, color = "#2ca02c",
                   stroke = FALSE, fillOpacity = 0.9, group = "Grocery",
                   popup = ~as.character(STORENAME %||% NAME)) |>
  addCircleMarkers(data = liquor, radius = 3, color = "#d62728",
                   stroke = FALSE, fillOpacity = 0.5, group = "Liquor") |>
  addCircleMarkers(data = farmers, radius = 5, color = "#1f77b4",
                   stroke = FALSE, fillOpacity = 0.9, group = "Farmers Mkt") |>
  addCircleMarkers(data = metro, radius = 4, color = "#000",
                   stroke = TRUE, weight = 1, fillOpacity = 0.8, group = "Metro") |>
  addLayersControl(
    overlayGroups = c("Median HH Income","% Poverty","Wards",
                      "Grocery","Liquor","Farmers Mkt","Metro"),
    options = layersControlOptions(collapsed = FALSE)
  ) |>
  hideGroup(c("% Poverty","Liquor","Farmers Mkt"))

dir.create(here("output"), showWarnings = FALSE)
htmlwidgets::saveWidget(m, here("output", "00_overview_map.html"),
                        selfcontained = FALSE)
message("Wrote output/00_overview_map.html")

summary_tbl <- tibble(
  layer = c("ACS tracts","ACS block groups","Wards","Grocery",
            "Liquor","Farmers Mkts","Metro stations","Tree canopy CBGs"),
  n = c(nrow(acs_t), nrow(acs_bg), nrow(wards), nrow(grocery),
        nrow(liquor), nrow(farmers), nrow(metro), nrow(canopy))
)
print(summary_tbl)
