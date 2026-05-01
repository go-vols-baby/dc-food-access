suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})

sp <- here("data","spatial"); out <- here("output"); dir.create(out, showWarnings = FALSE)

# ---- data --------------------------------------------------------------
profile_geo <- read_sf(file.path(sp, "neighborhood_profile.geojson"))
acs <- read_sf(file.path(sp, "acs_tract_2023.geojson")) |>
  mutate(pct_poverty = pop_below_povertyE / pop_poverty_universeE)
nb  <- read_sf(file.path(sp, "neighborhood_clusters.geojson")) |>
  st_make_valid()
grocery <- read_sf(file.path(sp, "grocery_stores.geojson")) |> filter(!st_is_empty(geometry))
liquor_a <- read_sf(file.path(sp, "liquor_licenses.geojson")) |> filter(!st_is_empty(geometry))
liquor_c <- read_sf(file.path(sp, "liquor_cancelled.geojson")) |> filter(!st_is_empty(geometry))
metro <- read_sf(file.path(sp, "metro_stations.geojson")) |> filter(!st_is_empty(geometry))
wards <- read_sf(file.path(sp, "wards_2022.geojson"))

# ---- targets -----------------------------------------------------------
targets <- tribble(
  ~match, ~headline,
  "Shaw, Logan Circle",
    "Boom-time density: highest 311 rodent rate in town meets a six-figure neighborhood",
  "Dupont Circle",
    "Federal-corridor flagship: 268 liquor licenses, 56 cancelled in three years",
  "Downtown, Chinatown",
    "The 9-to-5 economy: 286 venues, 54 cancellations, and a daytime population that vanished",
  "Columbia Heights, Mt. Pleasant",
    "DC's densest melting pot - and where heat x poverty x transit dependence intersect",
  "Howard University, Le Droit Park, Cardozo/Shaw",
    "Around Howard: a young, dense, restaurant-heavy corridor with a real cancellation rate"
)

picks <- profile_geo |>
  st_drop_geometry() |>
  mutate(headline = map_chr(neighborhoods, function(nm) {
    hit <- targets$headline[map_lgl(targets$match, ~ str_detect(nm, fixed(.x)))]
    if (length(hit)) hit[1] else NA_character_
  })) |>
  filter(!is.na(headline))

cat("Picked clusters:\n")
print(picks |> select(label = neighborhoods, headline, pop_est, median_income))

# ---- theme -------------------------------------------------------------
ACCENT <- "#0d3a66"; WARM <- "#b94a48"; NEUTRAL <- "grey80"

theme_card <- function(base = 10) {
  theme_minimal(base_size = base, base_family = "sans") +
    theme(
      plot.title = element_text(face = "bold", size = rel(1.0), color = "grey15"),
      plot.subtitle = element_text(color = "grey45", size = rel(0.85),
                                   margin = margin(b = 4)),
      plot.title.position = "plot",
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(color = "grey92", linewidth = 0.3),
      axis.line.x = element_line(color = "grey25", linewidth = 0.3),
      axis.title = element_text(color = "grey35", size = rel(0.85)),
      axis.text  = element_text(color = "grey25"),
      legend.position = "top",
      legend.justification = "left",
      legend.title = element_text(size = rel(0.85), color = "grey25"),
      legend.text  = element_text(size = rel(0.85), color = "grey25"),
      strip.text = element_text(face = "bold", color = "grey15", hjust = 0),
      strip.background = element_blank()
    )
}

# DC-wide medians for comparison
dc <- profile_geo |> st_drop_geometry()
DC <- list(
  median_income = median(dc$median_income, na.rm = TRUE),
  pct_poverty   = median(dc$pct_poverty,   na.rm = TRUE),
  pct_no_veh    = median(dc$pct_no_veh,    na.rm = TRUE),
  HSEI          = median(dc$HSEI,          na.rm = TRUE),
  tree_cover    = median(dc$tree_cover,    na.rm = TRUE),
  impervious    = median(dc$impervious,    na.rm = TRUE),
  km_to_grocery = median(dc$km_to_grocery, na.rm = TRUE),
  liquor_per_10k = median(dc$liquor_per_10k, na.rm = TRUE),
  rodent_per_1k_pop = median(dc$rodent_per_1k_pop, na.rm = TRUE)
)

# ---- card builder ------------------------------------------------------
build_card <- function(row) {
  cl <- row$cluster
  nm <- row$neighborhoods
  this <- profile_geo |> filter(cluster == cl)
  this_geom <- st_geometry(this)
  bbox <- st_bbox(this_geom) |> as.numeric()
  pad  <- 0.008
  bbox <- bbox + c(-pad, -pad, pad, pad)
  bb_obj <- st_bbox(c(xmin=bbox[1], ymin=bbox[2],
                      xmax=bbox[3], ymax=bbox[4]), crs = 4326)
  clip <- function(x) {
    suppressWarnings({
      tryCatch(st_crop(st_make_valid(x), bb_obj),
               error = function(e) x[0, ])
    })
  }

  # ---- 1. location map (DC outline + cluster highlight) ---------------
  p_loc <- ggplot() +
    geom_sf(data = wards, fill = "grey95", color = "grey80", linewidth = 0.3) +
    geom_sf(data = this, fill = ACCENT, color = NA, alpha = 0.85) +
    labs(title = "Where in DC") +
    theme_void(base_size = 9) +
    theme(plot.title = element_text(face = "bold", color = "grey25",
                                     size = rel(1.1), hjust = 0.5))

  # ---- 2. heat / income choropleth zoom ------------------------------
  acs_clip <- clip(acs)
  liq_clip  <- suppressWarnings(suppressMessages(
    st_filter(liquor_a, this, .predicate = st_within)))
  liq_c_clip <- suppressWarnings(suppressMessages(
    st_filter(liquor_c, this, .predicate = st_within)))
  groc_near <- clip(grocery)
  metro_near <- clip(metro)

  p_zoom <- ggplot() +
    geom_sf(data = acs_clip, aes(fill = pct_poverty),
            color = "white", linewidth = 0.15) +
    geom_sf(data = this, fill = NA, color = "black", linewidth = 0.7) +
    geom_sf(data = liq_clip, color = "#888888", size = 0.5, alpha = 0.7) +
    geom_sf(data = groc_near, color = "#2ca02c", size = 2.5, shape = 17) +
    geom_sf(data = liq_c_clip, color = WARM, size = 1.4, alpha = 0.9) +
    geom_sf(data = metro_near, color = "black", size = 2.4,
            shape = 21, fill = "yellow", stroke = 0.6) +
    scale_fill_stepsn("% poverty", colours = c("#f5f5f5","#cccccc","#969696",
                                                "#636363","#252525"),
                      breaks = c(0.05, 0.10, 0.20, 0.30),
                      limits = c(0, 0.50),
                      labels = percent_format(accuracy = 1),
                      na.value = "grey95",
                      show.limits = TRUE) +
    coord_sf(xlim = c(bbox[1], bbox[3]), ylim = c(bbox[2], bbox[4])) +
    labs(title = "Zoom",
         subtitle = "Triangles: grocery. Red dots: cancelled liquor. Yellow circles: metro. Grey dots: active liquor.") +
    theme_void(base_size = 9) +
    theme(plot.title = element_text(face = "bold", color = "grey25",
                                     size = rel(1.1)),
          plot.subtitle = element_text(color = "grey45", size = rel(0.85)),
          legend.position = "bottom",
          legend.key.width = unit(20, "pt"),
          legend.key.height = unit(6, "pt"))

  # ---- 3. comparison bars vs DC median --------------------------------
  metric_tbl <- tibble(
    metric = c("Median income ($)", "% in poverty", "% no vehicle",
               "Heat Sensitivity Idx", "% tree cover",
               "Liquor licences / 10k", "Rodent 311 / 1k pop"),
    nb     = c(row$median_income, row$pct_poverty * 100, row$pct_no_veh * 100,
               row$HSEI, row$tree_cover * 100,
               row$liquor_per_10k, row$rodent_per_1k_pop),
    dc     = c(DC$median_income, DC$pct_poverty * 100, DC$pct_no_veh * 100,
               DC$HSEI, DC$tree_cover * 100,
               DC$liquor_per_10k, DC$rodent_per_1k_pop)
  ) |>
    mutate(rel = nb / dc,
           direction = if_else(rel >= 1, "Above DC median", "Below DC median"),
           lab = case_when(
             metric == "Median income ($)" ~ paste0("$", format(round(nb), big.mark = ",")),
             TRUE ~ formatC(nb, digits = 2, format = "f")
           ))

  p_cmp <- metric_tbl |>
    mutate(metric = fct_reorder(metric, rel)) |>
    ggplot(aes(rel, metric, fill = direction)) +
    geom_col(width = 0.6) +
    geom_vline(xintercept = 1, color = "grey25", linewidth = 0.4) +
    geom_text(aes(label = lab), hjust = -0.1, size = 3, color = "grey20") +
    scale_x_continuous(labels = function(x) paste0(round(x, 1), "×"),
                       expand = expansion(c(0.02, 0.30))) +
    scale_fill_manual(values = c("Above DC median" = ACCENT,
                                  "Below DC median" = NEUTRAL),
                       name = NULL) +
    labs(title = "How this neighborhood differs from DC",
         subtitle = "Ratio of neighborhood value to citywide cluster median.",
         x = NULL, y = NULL) +
    theme_card() +
    theme(panel.grid.major.y = element_blank())

  # ---- 4. headline number block ---------------------------------------
  p_nums <- ggplot() +
    annotate("text", x = 0, y = 1, hjust = 0, vjust = 1,
             label = nm, size = 5.5, fontface = "bold", color = "grey15") +
    annotate("text", x = 0, y = 0.83, hjust = 0, vjust = 1,
             label = row$headline, size = 3.6, color = "grey35",
             fontface = "italic") +
    annotate("text", x = 0,  y = 0.55, hjust = 0, vjust = 1,
             label = paste0("Population\n", format(round(row$pop_est),
                                                    big.mark = ",")),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0.25,  y = 0.55, hjust = 0, vjust = 1,
             label = paste0("Median HH income\n$",
                            format(round(row$median_income), big.mark = ",")),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0.55,  y = 0.55, hjust = 0, vjust = 1,
             label = paste0("Distance to grocery\n", round(row$km_to_grocery, 2),
                            " km"),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0.85,  y = 0.55, hjust = 0, vjust = 1,
             label = paste0("HSEI\n", round(row$HSEI, 2)),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0,    y = 0.25, hjust = 0, vjust = 1,
             label = paste0("Liquor licences\n",
                            row$n_liquor_active, " active · ",
                            row$n_liquor_cancelled, " cancelled"),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0.35, y = 0.25, hjust = 0, vjust = 1,
             label = paste0("Grocery stores\n", row$n_grocery,
                            "  ·  Farmers mkt: ", row$n_farmers),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    annotate("text", x = 0.7,  y = 0.25, hjust = 0, vjust = 1,
             label = paste0("311 rodent / 1k pop\n",
                            round(row$rodent_per_1k_pop, 1)),
             size = 3.4, color = "grey20", lineheight = 1.05) +
    xlim(0, 1.2) + ylim(0, 1) +
    theme_void() +
    theme(plot.margin = margin(8, 12, 4, 14))

  # ---- compose -------------------------------------------------------
  layout <- "
  AAAAAAAAAA
  BBBBCCCCCC
  DDDDDDDDDD
  "
  card <- p_nums + p_loc + p_zoom + p_cmp +
    plot_layout(design = layout, heights = c(1, 2.4, 2.2)) +
    plot_annotation(theme = theme(plot.background = element_rect(fill = "white",
                                                                  color = NA)))
  card
}

# ---- render ------------------------------------------------------------
pdf_path <- file.path(out, "neighborhood_cards.pdf")
pdf(pdf_path, width = 9.5, height = 12, useDingbats = FALSE,
    title = "DC Neighborhood Profile Cards")
for (i in seq_len(nrow(picks))) {
  print(build_card(picks[i, ]))
}
dev.off()
cat("\nWrote ", pdf_path, "\n", sep="")
