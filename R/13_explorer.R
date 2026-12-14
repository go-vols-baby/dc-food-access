suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(leaflet)
  library(crosstalk); library(DT); library(htmltools); library(htmlwidgets)
})

sp <- here("data","spatial"); out <- here("output"); dir.create(out, showWarnings = FALSE)

acs      <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  mutate(
    pct_poverty = pop_below_povertyE / pop_poverty_universeE,
    pct_no_veh  = hh_no_vehicleE / hh_totalE,
    pct_snap    = hh_snapE / hh_snap_universeE
  )
comp     <- read_sf(file.path(sp, "tract_composite.geojson"))
wards    <- read_sf(file.path(sp, "wards_2022.geojson"))
grocery  <- read_sf(file.path(sp, "grocery_stores.geojson")) |>
  filter(!st_is_empty(geometry))
liquor   <- read_sf(file.path(sp, "liquor_licenses.geojson")) |>
  filter(!st_is_empty(geometry))
liq_end  <- read_sf(file.path(sp, "liquor_cancelled.geojson")) |>
  filter(!st_is_empty(geometry))
metro    <- read_sf(file.path(sp, "metro_stations.geojson"))

# --- Build a unified points table for the explorer ----------------------
grocery_tbl <- grocery |>
  st_drop_geometry() |>
  bind_cols(grocery |> st_coordinates() |> as_tibble()) |>
  transmute(name = STORENAME, kind = "Grocery", address = ADDRESS,
            ward = WARD, zipcode = as.character(ZIPCODE),
            year_first = NA_integer_,
            lat = Y, lon = X)

# parse first PRESENT year for grocery
present_cols <- grep("^PRESENT[0-9]+$", names(grocery), value = TRUE)
years <- as.integer(sub("PRESENT","", present_cols))
years <- ifelse(years < 50, 2000 + years, 1900 + years)
g_attr <- grocery |> st_drop_geometry()
first_y <- map_int(seq_len(nrow(g_attr)), function(i) {
  flags <- as.character(unlist(g_attr[i, present_cols]))
  hits <- which(tolower(flags) %in% c("yes","y","1","true"))
  if (!length(hits)) NA_integer_ else min(years[hits])
})
grocery_tbl$year_first <- first_y

liquor_tbl <- liquor |>
  st_drop_geometry() |>
  bind_cols(liquor |> st_coordinates() |> as_tibble()) |>
  transmute(name = TRADE_NAME %||% APPLICANT, kind = "Liquor (active)",
            address = ADDRESS, ward = WARD,
            zipcode = as.character(ZIPCODE),
            year_first = NA_integer_, lat = Y, lon = X)

liq_end_tbl <- liq_end |>
  st_drop_geometry() |>
  bind_cols(liq_end |> st_coordinates() |> as_tibble()) |>
  transmute(name = TRADE_NAME %||% APPLICANT, kind = "Liquor (cancelled)",
            address = ADDRESS, ward = MAR_WARD,
            zipcode = as.character(ZIPCODE),
            year_first = lubridate::year(as.Date(as.POSIXct(CANCELLATION_DATE/1000,
                                                            origin="1970-01-01"))),
            lat = Y, lon = X)

points <- bind_rows(grocery_tbl, liquor_tbl, liq_end_tbl) |>
  filter(!is.na(lat), !is.na(lon)) |>
  mutate(name = coalesce(name, "(unnamed)"),
         ward = coalesce(ward, "Unknown"))

cat("Total points in explorer: ", nrow(points), "\n")
cat("By kind:\n"); print(count(points, kind))

points <- points |> mutate(uid = row_number())
sd <- SharedData$new(points, key = ~uid)

# --- Color palettes for choropleths -------------------------------------
pal_burden  <- colorNumeric("inferno", comp$burden, na.color = "#cccccc",
                            reverse = TRUE)
pal_inc     <- colorNumeric("viridis", acs$median_hh_incomeE, na.color = "#cccccc")
pal_pov     <- colorNumeric("magma",   acs$pct_poverty,        na.color = "#cccccc")
pal_noveh   <- colorNumeric("plasma",  acs$pct_no_veh,         na.color = "#cccccc")
pal_kind    <- colorFactor(c("Grocery"="#2ca02c",
                             "Liquor (active)"="#d62728",
                             "Liquor (cancelled)"="#000000"),
                           domain = c("Grocery","Liquor (active)","Liquor (cancelled)"))

# --- Leaflet map --------------------------------------------------------
m <- leaflet(sd, options = leafletOptions(preferCanvas = TRUE)) |>
  addProviderTiles("CartoDB.Positron", group = "Light") |>
  addProviderTiles("CartoDB.DarkMatter", group = "Dark") |>
  addPolygons(data = comp,
              fillColor = ~pal_burden(burden), fillOpacity = 0.75,
              weight = 0.4, color = "white",
              label = ~sprintf("Tract %s — burden: %.2f", GEOID, burden),
              group = "Composite burden") |>
  addPolygons(data = acs,
              fillColor = ~pal_inc(median_hh_incomeE), fillOpacity = 0.75,
              weight = 0.4, color = "white",
              label = ~sprintf("Tract %s — $%s",
                               GEOID, format(median_hh_incomeE, big.mark=",")),
              group = "Median income") |>
  addPolygons(data = acs,
              fillColor = ~pal_pov(pct_poverty), fillOpacity = 0.75,
              weight = 0.4, color = "white",
              label = ~sprintf("%.0f%% poverty", pct_poverty * 100),
              group = "% poverty") |>
  addPolygons(data = acs,
              fillColor = ~pal_noveh(pct_no_veh), fillOpacity = 0.75,
              weight = 0.4, color = "white",
              label = ~sprintf("%.0f%% no vehicle", pct_no_veh * 100),
              group = "% no vehicle") |>
  addPolygons(data = wards, fill = FALSE, color = "black", weight = 1.5,
              group = "Wards") |>
  addCircleMarkers(lng = ~lon, lat = ~lat,
                   radius = 4,
                   color = ~pal_kind(kind),
                   stroke = FALSE, fillOpacity = 0.85,
                   label = ~paste0(name, " — ", kind, " — ", address),
                   group = "Points (filtered)") |>
  addLegend("bottomright", pal = pal_burden, values = comp$burden,
           title = "Burden", group = "Composite burden") |>
  addLegend("bottomright", pal = pal_inc, values = acs$median_hh_incomeE,
           title = "Median income", group = "Median income",
           labFormat = labelFormat(prefix = "$")) |>
  addLegend("bottomright", pal = pal_pov, values = acs$pct_poverty,
           title = "% poverty", group = "% poverty",
           labFormat = labelFormat(suffix = "%",
                                   transform = function(x) round(x*100))) |>
  addLegend("bottomright", pal = pal_noveh, values = acs$pct_no_veh,
           title = "% no vehicle", group = "% no vehicle",
           labFormat = labelFormat(suffix = "%",
                                   transform = function(x) round(x*100))) |>
  addLegend("bottomright", pal = pal_kind,
           values = c("Grocery","Liquor (active)","Liquor (cancelled)"),
           title = "Point type", group = "Points (filtered)") |>
  addLayersControl(
    baseGroups = c("Light", "Dark"),
    overlayGroups = c("Composite burden","Median income","% poverty",
                      "% no vehicle","Wards","Points (filtered)"),
    options = layersControlOptions(collapsed = FALSE, autoZIndex = TRUE)
  ) |>
  hideGroup(c("Median income","% poverty","% no vehicle")) |>
  setView(lng = -77.02, lat = 38.905, zoom = 12)

# --- DT data explorer ---------------------------------------------------
tbl <- datatable(sd,
                 extensions = c("Buttons","Scroller"),
                 rownames = FALSE,
                 filter = "top",
                 options = list(
                   dom = "Bfrtip",
                   buttons = c("csv","excel","copy"),
                   pageLength = 12,
                   scrollX = TRUE,
                   columnDefs = list(list(visible = FALSE, targets = c(6,7,8))) # hide lat, lon, uid
                 ),
                 colnames = c("Name","Type","Address","Ward","ZIP","First year",
                              "Lat","Lon","uid")) |>
  formatStyle("kind",
              backgroundColor = styleEqual(
                c("Grocery","Liquor (active)","Liquor (cancelled)"),
                c("#e8f5e8","#fdecea","#eeeeee")))

# --- Filter widgets -----------------------------------------------------
filters <- div(
  style = "padding:8px; background:#f7f7f7; border-radius:6px; margin-bottom:6px",
  h4("Filters", style = "margin:0 0 8px 0"),
  bscols(widths = c(3, 3, 3, 3),
    filter_checkbox("kind", "Type", sd, ~kind, inline = TRUE),
    filter_select("ward", "Ward", sd, ~ward, multiple = TRUE),
    filter_slider("year_first", "First year (groceries) / cancellation year (liquor)",
                  sd, ~year_first, step = 1, sep = ""),
    div(
      tags$label(style = "font-weight:600", "Show on map"),
      tags$p(style = "font-size:12px;color:#555;margin:4px 0",
             "Use the layer control on the map to toggle choropleths.",
             br(),
             "NA tracts: pick 'Composite burden' and missing tracts render light grey.")
    )
  )
)

page <- tagList(
  tags$head(
    tags$meta(charset = "utf-8"),
    tags$title("DC Food Access — Explorer"),
    tags$style(HTML("
      body { font-family: -apple-system, Segoe UI, Roboto, sans-serif; margin: 14px;
             background:#fff; color:#222; }
      h2 { margin:0 0 6px 0 } h4 { margin:0 0 4px 0 }
      .leaflet { border:1px solid #ddd; border-radius:6px }
      table.dataTable { font-size:13px }
    "))
  ),
  h2("DC Food Access — Interactive Explorer"),
  tags$p(style = "color:#555;margin:0 0 12px 0",
         "Composite burden = mean of (heat sensitivity, poverty, distance to grocery, no-vehicle %), each rescaled 0–1. ",
         "Filter the points using the controls below; the map and table update together. Toggle map layers via the control on the map's right edge."),
  filters,
  div(style = "display:flex; gap:12px; align-items:flex-start;",
      div(style = "flex:1.4; min-width:0", m),
      div(style = "flex:1; min-width:0", tbl))
)

save_html(page, file.path(out, "01_explorer.html"))
cat("\nWrote ", file.path(out, "01_explorer.html"), "\n", sep="")
