# Page-builder helpers for the human-geography packet. Each function returns
# a list with $map (ggplot), $tab (kable LaTeX), $narr (character) so the
# Quarto orchestrator can compose pages uniformly.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales)
  library(ggplot2); library(kableExtra); library(patchwork); library(ggrepel)
})

# ============================================================================
# variable map page (continuous scale): one variable across DC at hex level.
# ============================================================================
make_variable_page <- function(var,
                                label,
                                insight,
                                palette = scale_fill_viridis_c(option = "viridis"),
                                fmt = identity,
                                tab_caption = NULL,
                                tab = NULL) {
  m <- read_csv(here::here("data","processed","hex_master_v2.csv"),
                show_col_types = FALSE)
  hex_map <- HEX |>
    left_join(m |> select(cell_id, all_of(var)), by = "cell_id") |>
    left_join(RMASK |> select(cell_id, is_water), by = "cell_id")
  hex_map[[var]] <- ifelse(hex_map$is_water, NA_real_, hex_map[[var]])

  p <- base_dc_map(hex_map, fill_var = var, palette = palette,
                    fill_type = "continuous", legend_title = NULL)

  if (is.null(tab)) {
    by_region <- m |>
      left_join(read_csv(here::here("data","processed","hex_cluster_C3.csv"),
                          show_col_types = FALSE), by = "cell_id") |>
      left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
      filter(!is_water, !is.na(cluster_k5)) |>
      mutate(region = apply_directional_name(cluster_k5, "C3_k5")) |>
      group_by(region) |>
      summarise(median = median(.data[[var]], na.rm = TRUE),
                mean   = mean(.data[[var]], na.rm = TRUE),
                .groups = "drop") |>
      mutate(median = fmt(median), mean = fmt(mean))
    tab <- by_region
  }

  list(map = p, tab = tab, label = label, insight = insight,
       caption = tab_caption %||% sprintf("%s by demographic region.", label))
}

# ============================================================================
# variable map page (discrete / cluster fill).
# ============================================================================
make_cluster_page <- function(cluster_csv,
                               system_id,
                               label,
                               insight,
                               palette = CLUSTER_PAL) {
  cl <- read_csv(cluster_csv, show_col_types = FALSE)
  cluster_col <- intersect(c("cluster_k5","cluster"), names(cl))[1]
  cl <- cl |>
    mutate(cluster = apply_directional_name(.data[[cluster_col]], system_id)) |>
    left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
    mutate(cluster = if_else(is_water, NA, cluster))
  hex_map <- HEX |> left_join(cl |> select(cell_id, cluster), by = "cell_id")
  p <- base_dc_map(hex_map, fill_var = "cluster", palette = palette,
                    fill_type = "discrete", legend_title = NULL)

  m <- read_csv(here::here("data","processed","hex_master_v2.csv"),
                show_col_types = FALSE)
  cells_in <- cl |> select(cell_id, cluster)
  joined <- m |> left_join(cells_in, by = "cell_id") |>
    left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
    filter(!is_water, !is.na(cluster))
  tab <- joined |>
    group_by(cluster) |>
    summarise(
      Cells   = n(),
      Income  = scales::dollar(median(median_hh_income, na.rm = TRUE), accuracy = 1000),
      `% pov` = sprintf("%.0f%%", 100 * median(pct_poverty, na.rm = TRUE)),
      Canopy  = sprintf("%.0f%%", median(canopy_pct_2011, na.rm = TRUE)),
      Imperv  = sprintf("%.0f%%", median(P_IMPSURF, na.rm = TRUE)),
      `Air T` = sprintf("%.1f", median(AIRTEMP_MEAN, na.rm = TRUE)),
      `d.groc`= scales::comma(median(d_grocery_m, na.rm = TRUE), accuracy = 10),
      .groups = "drop") |>
    rename(Region = cluster)
  list(map = p, tab = tab, label = label, insight = insight,
       caption = "Median values across the listed feature set, per region.")
}

# ============================================================================
# small-multiple time-panel page: same variable across years.
# ============================================================================
make_time_panel_page <- function(panels, label, insight, fill_label = NULL,
                                  pal = scale_fill_viridis_c(option = "viridis"),
                                  ncol = 3) {
  # panels: list with elements named by year, each a tibble with cell_id + value
  ps <- imap(panels, function(d, yr) {
    h <- HEX |> left_join(d, by = "cell_id") |>
      left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
      mutate(value = if_else(is_water, NA_real_, value))
    p <- ggplot() +
      geom_sf(data = h, aes(fill = value), color = NA) +
      geom_sf(data = WATER, fill = "white", color = NA) +
      geom_sf(data = WARDS, fill = NA, color = "grey25", linewidth = 0.3) +
      pal +
      coord_sf(expand = FALSE) +
      labs(title = yr) +
      theme_packet_map() +
      theme(plot.title = element_text(face = "bold", size = rel(0.95),
                                       margin = margin(b = 2)))
    p
  })
  patchwork::wrap_plots(ps, ncol = ncol, guides = "collect") &
    theme(legend.position = "bottom")
}

# ============================================================================
# variable distribution figure (used inside deep-dive pages).
# ============================================================================
make_dist_overlay <- function(variable, focus_label, fmt = identity,
                               focus_col, all_data) {
  ggplot() +
    geom_density(data = all_data, aes(.data[[variable]]),
                 fill = "grey80", color = "grey50", alpha = 0.5) +
    geom_density(data = focus_col, aes(.data[[variable]]),
                 fill = "#0d3a66", color = "#0d3a66", alpha = 0.45) +
    annotate("text", x = -Inf, y = Inf,
             label = focus_label, hjust = -0.05, vjust = 1.6,
             color = "#0d3a66", size = 3, fontface = "bold") +
    theme_minimal(base_size = 9) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(),
          axis.title = element_blank())
}

# ============================================================================
# sub-cluster: re-cluster cells WITHIN one C3 region using physical features
# ============================================================================
sub_cluster_within <- function(parent_label, k = 4, seed = 42) {
  m <- read_csv(here::here("data","processed","hex_master_v2.csv"),
                show_col_types = FALSE)
  cl <- read_csv(here::here("data","processed","hex_cluster_C3.csv"),
                  show_col_types = FALSE) |>
    mutate(region = apply_directional_name(cluster_k5, "C3_k5"))
  joined <- m |> left_join(cl |> select(cell_id, region), by = "cell_id") |>
    left_join(RMASK |> select(cell_id, is_water), by = "cell_id") |>
    filter(region == parent_label, !is_water)

  feats <- c("elev_m","slope_deg","canopy_pct_2011","P_IMPSURF",
             "AIRTEMP_MEAN","d_grocery_m","d_metro_m","pct_no_veh")
  X <- joined |> select(cell_id, all_of(feats)) |>
    filter(if_all(all_of(feats), ~ !is.na(.x)))
  if (nrow(X) < k * 5) return(NULL)
  scaled <- X |> select(-cell_id) |>
    mutate(across(c(d_grocery_m, d_metro_m), log1p)) |>
    mutate(across(everything(), ~ as.numeric(scale(.x))))
  set.seed(seed)
  fit <- kmeans(scaled, centers = k, nstart = 25, iter.max = 50)
  X$sub_cluster <- factor(fit$cluster)

  centroids <- X |>
    group_by(sub_cluster) |>
    summarise(across(all_of(feats), ~ round(mean(.x, na.rm = TRUE), 1)),
              n_cells = n()) |>
    arrange(sub_cluster)

  list(cells = X |> select(cell_id, sub_cluster),
       centroids = centroids)
}
