# Shared setup chunk for every cluster-packet Quarto page.
# Loads helpers, palettes, river mask, neighborhood overlay.

suppressPackageStartupMessages({
  for (p in c("ggrepel"))
    if (!p %in% rownames(installed.packages()))
      install.packages(p, repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(here); library(scales)
  library(patchwork); library(ggplot2); library(kableExtra); library(knitr)
  library(ggrepel)
})
source(here("R","_helpers.R"))
source(here("R","_directional_names.R"))
source(here("R","_river_mask.R"))

# ------- consistent palette across the packet ------------------------------
ACCENT  <- "#0d3a66"
WARM    <- "#b94a48"
NEUTRAL <- "grey80"

CLUSTER_PAL <- c(
  "Northeast"         = "#1f77b4",
  "North Central"     = "#2ca02c",
  "Inner West"        = "#9467bd",
  "Upper Northwest"   = "#ff7f0e",
  "East of the River" = "#d62728",
  "Upper Northwest"   = "#ff7f0e",
  "Riverbottom"       = "#7fbfbf",
  "Downtown Core"     = "#d62728",
  "Rock Creek Corridor" = "#2ca02c",
  "Mid-City"          = "#9467bd",
  "Central Spine"     = "#1f77b4",
  "Inner Northwest"   = "#9467bd",
  "Far East"          = "#d62728",
  "Mid Ring"          = "#2ca02c",
  "Outer NW + East"   = "#ff7f0e",
  "Mixed City"        = "grey60",
  "Federal Mall & Riverfront" = "#1f77b4",
  "Residential Neighborhoods" = "#9467bd",
  "Upper NW Forested" = "#ff7f0e",
  "Downtown / Inner"  = "#d62728",
  "Federal Core"      = "#1f77b4"
)

# ------- minimalist map theme ---------------------------------------------
theme_packet_map <- function(base = 9) {
  theme_void(base_size = base, base_family = "sans") +
    theme(
      plot.title    = element_blank(),
      plot.subtitle = element_blank(),
      legend.position = "right",
      legend.title  = element_blank(),
      legend.text   = element_text(size = rel(0.85), color = "grey25"),
      legend.key.height = unit(8, "pt"),
      legend.key.width  = unit(8, "pt"),
      plot.margin   = margin(0, 0, 0, 0)
    )
}

# ------- shared spatial layers --------------------------------------------
sp <- here("data","spatial")
HEX     <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(4326)
WATER   <- read_sf(file.path(sp, "waterbodies.geojson")) |>
  st_make_valid() |> st_transform(4326)
NEIGHBS <- read_sf(file.path(sp, "neighborhood_clusters.geojson")) |>
  st_make_valid() |> st_transform(4326)
WARDS   <- read_sf(file.path(sp, "wards_2022.geojson")) |> st_transform(4326)
RMASK   <- river_mask(threshold = 0.6)

# Pre-computed centroids for callout-style labels
NEIGH_CENT_RAW <- suppressWarnings(
  cbind(NEIGHBS, st_coordinates(st_point_on_surface(NEIGHBS)))
) |> as_tibble() |>
  mutate(short_name = vapply(strsplit(NBH_NAMES, ","),
                             \(x) trimws(x[[1]]), character(1)))

# Curated subset of well-known DC neighborhoods to label
KNOWN_NEIGH <- c(
  "Georgetown","Dupont Circle","Logan Circle","Shaw","Adams Morgan",
  "Mt. Pleasant","Columbia Heights","Petworth","Friendship Heights",
  "Tenleytown","Cleveland Park","Brightwood","Bloomingdale",
  "Capitol Hill","NoMa","Navy Yard","Anacostia","Hillcrest",
  "Brookland","Takoma","Foggy Bottom","Glover Park","Palisades",
  "Trinidad","Deanwood","Congress Heights"
)

NEIGH_CENT <- NEIGH_CENT_RAW |>
  filter(short_name %in% KNOWN_NEIGH |
         vapply(NBH_NAMES, \(s) any(sapply(KNOWN_NEIGH,
                                            \(k) grepl(k, s, fixed = TRUE))),
                logical(1)))

# Radial-outward nudge from city centroid for callout placement
.bb <- st_bbox(HEX)
.city_cx <- mean(c(.bb$xmin, .bb$xmax))
.city_cy <- mean(c(.bb$ymin, .bb$ymax))
NEIGH_CENT <- NEIGH_CENT |>
  mutate(.dx = X - .city_cx, .dy = Y - .city_cy,
         .len = pmax(sqrt(.dx^2 + .dy^2), 1e-6),
         nudge_x = (.dx / .len) * 0.04,
         nudge_y = (.dy / .len) * 0.04)

WARD_CENT <- suppressWarnings(
  cbind(WARDS, st_coordinates(st_point_on_surface(WARDS)))
) |> as_tibble() |>
  mutate(ward_num = sub("Ward ", "", as.character(NAME)))

# ------- cluster-page renderer --------------------------------------------
render_cluster_page <- function(cluster_csv, system_id, palette = CLUSTER_PAL,
                                 caption_one_liner) {
  cl <- read_csv(cluster_csv, show_col_types = FALSE)
  cluster_col <- intersect(c("cluster_k5","cluster"), names(cl))[1]
  cl <- cl |>
    mutate(cluster = apply_directional_name(.data[[cluster_col]], system_id)) |>
    left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
    mutate(cluster = if_else(is_water, NA, cluster))
  hex_map <- HEX |> left_join(cl |> select(cell_id, cluster), by = "cell_id")

  p <- base_dc_map(hex_map, fill_var = "cluster",
                    palette = palette, fill_type = "discrete")
  p
}

# ------- canonical base-layer map renderer --------------------------------
# Used for every page in the packet. fill_type is "discrete" (palette = named
# vector) or "continuous" (palette = ggplot scale fn taking values).
base_dc_map <- function(hex_map,
                        fill_var,
                        palette,
                        fill_type = c("discrete","continuous"),
                        legend_title = NULL,
                        bbox_pad = 0.012) {
  fill_type <- match.arg(fill_type)
  bb <- st_bbox(HEX)
  xlim <- c(bb$xmin - bbox_pad * 2, bb$xmax + bbox_pad * 6)   # extra room right
  ylim <- c(bb$ymin - bbox_pad * 1, bb$ymax + bbox_pad * 1)

  p <- ggplot() +
    geom_sf(data = hex_map, aes(fill = .data[[fill_var]]), color = NA) +
    geom_sf(data = WATER, fill = "white", color = NA) +
    geom_sf(data = NEIGHBS, fill = NA, color = "grey55",
            linewidth = 0.15, alpha = 0.6)

  # Big translucent ward numbers (subtle reference points)
  p <- p +
    geom_sf(data = WARDS, fill = NA, color = "grey25", linewidth = 0.45) +
    geom_text(data = WARD_CENT, aes(X, Y, label = ward_num),
              size = 18, alpha = 0.32, color = "grey5",
              fontface = "bold")

  # Callout neighborhood labels: pushed radially outside the city outline
  p <- p +
    geom_text_repel(
      data = NEIGH_CENT, aes(X, Y, label = short_name),
      nudge_x = NEIGH_CENT$nudge_x, nudge_y = NEIGH_CENT$nudge_y,
      size = 2.2, color = "grey25", fontface = "italic",
      segment.color = "grey45", segment.size = 0.18, segment.alpha = 0.85,
      box.padding = 0.25, point.padding = 0.08,
      direction = "both", max.overlaps = Inf, max.iter = 20000,
      force = 0.6, force_pull = 0.05,
      min.segment.length = 0, seed = 42
    )

  if (fill_type == "discrete") {
    p <- p + scale_fill_manual(values = palette, na.value = "white",
                                drop = TRUE, name = legend_title)
  } else {
    p <- p + palette  # caller passes a scale_fill_*() expression
  }

  p +
    coord_sf(xlim = xlim, ylim = ylim, expand = FALSE) +
    theme_packet_map()
}
