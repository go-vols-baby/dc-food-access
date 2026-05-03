# Combine all six cluster analyses (C1-C6) into one PDF packet.
# Each cluster gets a page with map + centroid table + interpretation hints.
# A final page shows side-by-side comparison and cross-tabs.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales)
  library(patchwork); library(gridExtra); library(grid)
})
source(here("R","_helpers.R"))
source(here("R","_cluster_names.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")

m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(4326)

c1 <- read_csv(file.path(pr, "hex_cluster_C1.csv"), show_col_types = FALSE) |>
  rename(C1_k5 = cluster_k5, C1_k7 = cluster_k7)
c2 <- read_csv(file.path(pr, "hex_cluster_C2.csv"), show_col_types = FALSE) |>
  rename(C2_k5 = cluster_k5, C2_k7 = cluster_k7)
c3 <- read_csv(file.path(pr, "hex_cluster_C3.csv"), show_col_types = FALSE) |>
  rename(C3_k5 = cluster_k5, C3_k7 = cluster_k7)
c4 <- read_csv(file.path(pr, "hex_cluster_C4.csv"), show_col_types = FALSE) |>
  rename(C4 = cluster)
c6 <- read_csv(file.path(pr, "hex_cluster_C6.csv"), show_col_types = FALSE) |>
  rename(C6_k5 = cluster_k5, C6_k8 = cluster_k8)

c5_path <- file.path(pr, "hex_cluster_C5.csv")
c5 <- if (file.exists(c5_path)) {
  read_csv(c5_path, show_col_types = FALSE) |> rename(C5 = cluster)
} else {
  tibble(cell_id = m$cell_id, C5 = NA)
}

cell_clusters <- m |> select(cell_id) |>
  left_join(c1, by = "cell_id") |>
  left_join(c2, by = "cell_id") |>
  left_join(c3, by = "cell_id") |>
  left_join(c4, by = "cell_id") |>
  left_join(c5, by = "cell_id") |>
  left_join(c6, by = "cell_id") |>
  mutate(
    C1_k5 = apply_cluster_names(C1_k5, "C1_k5"),
    C2_k5 = apply_cluster_names(C2_k5, "C2_k5"),
    C3_k5 = apply_cluster_names(C3_k5, "C3_k5"),
    C4    = apply_cluster_names(C4,    "C4"),
    C6_k5 = apply_cluster_names(C6_k5, "C6_k5"),
    across(c(C1_k7, C2_k7, C3_k7, C5, C6_k8), ~ factor(.x))
  )

cell_geo <- hex |> left_join(cell_clusters, by = "cell_id")

PAL <- function(n, palette = "Set2")
  setNames(RColorBrewer::brewer.pal(max(3, n), palette)[seq_len(n)],
           as.character(seq_len(n)))

PAL_ALT <- function(vals, base = "Set2") {
  v <- if (is.factor(vals)) levels(droplevels(vals[!is.na(vals)]))
       else as.character(sort(unique(vals[!is.na(vals)])))
  setNames(RColorBrewer::brewer.pal(max(3, length(v)), base)[seq_along(v)], v)
}

# tiny map helper
mini_map <- function(geo, var, title, palette = "Set2") {
  ggplot(geo) +
    geom_sf(aes(fill = .data[[var]]), color = NA) +
    scale_fill_manual(values = PAL_ALT(geo[[var]], palette),
                       na.value = "grey92", name = NULL) +
    labs(title = title) +
    theme_void(base_size = 9) +
    theme(plot.title = element_text(face = "bold", size = rel(1)),
          legend.position = "right",
          legend.key.height = unit(8, "pt"),
          legend.key.width = unit(8, "pt"),
          legend.text = element_text(size = rel(0.7)))
}

# ---- per-cluster pages (full map + centroid table) ----
make_full_page <- function(geo, var, title, subtitle, centroid_csv, palette = "Set2") {
  cents <- if (file.exists(centroid_csv))
    read_csv(centroid_csv, show_col_types = FALSE)
  else NULL

  p_map <- ggplot(geo) +
    geom_sf(aes(fill = .data[[var]]), color = NA) +
    scale_fill_manual(values = PAL_ALT(geo[[var]], palette),
                       na.value = "grey92", name = "Cluster") +
    labs(title = title, subtitle = subtitle) +
    theme_void(base_size = 11) +
    theme(plot.title = element_text(face = "bold"),
          plot.subtitle = element_text(color = "grey45"),
          legend.position = "right")

  if (is.null(cents) || nrow(cents) == 0) return(p_map)
  show_cents <- cents
  if (ncol(show_cents) > 8) show_cents <- show_cents[, 1:8]
  show_cents <- show_cents |>
    mutate(across(where(is.numeric), ~ round(.x, 2)))
  tg <- tableGrob(show_cents, rows = NULL,
                  theme = ttheme_minimal(
                    core = list(fg_params = list(cex = 0.55)),
                    colhead = list(fg_params = list(cex = 0.6, fontface = "bold"),
                                   bg_params = list(fill = "grey92"))))
  p_map / wrap_elements(full = tg) + plot_layout(heights = c(3, 1))
}

# ---- side-by-side six panel ----
c5_present <- any(!is.na(cell_geo$C5))
c5_panel <- if (c5_present) {
  mini_map(cell_geo, "C5", "C5 · SKATER (spatial)")
} else {
  ggplot() + annotate("text", x = 0.5, y = 0.5,
                       label = "C5 — SKATER deferred\n(MST build too slow on full grid;\nwill rerun on coarsened mesh)",
                       hjust = 0.5, vjust = 0.5, size = 3.2, color = "grey45") +
    xlim(0, 1) + ylim(0, 1) + theme_void() +
    labs(title = "C5 · SKATER (deferred)") +
    theme(plot.title = element_text(face = "bold", size = rel(1)))
}
six_panel <- (mini_map(cell_geo, "C1_k5", "C1 · Physical (k=5)") +
              mini_map(cell_geo, "C2_k5", "C2 · Built env. (k=5)") +
              mini_map(cell_geo, "C3_k5", "C3 · Demographic (k=5)")) /
             (mini_map(cell_geo, "C4",    "C4 · PCA + HDBSCAN") +
              c5_panel +
              mini_map(cell_geo, "C6_k5", "C6 · Hierarchical Ward (k=5)")) +
  plot_annotation(
    title = "Six DC typologies, side-by-side",
    subtitle = "Same hex grid, different feature sets and methods. Compare which structures recur.",
    theme = theme(plot.title = element_text(face = "bold", size = 14),
                  plot.subtitle = element_text(color = "grey45"))
  )

# ---- cross-tab: do clusters agree? ----
xt_tbl <- cell_clusters |>
  filter(!is.na(C1_k5), !is.na(C3_k5)) |>
  count(C1_k5, C3_k5) |>
  pivot_wider(names_from = C3_k5, values_from = n, values_fill = 0,
              names_prefix = "C3_") |>
  arrange(C1_k5)

xt_grob <- tableGrob(xt_tbl, rows = NULL,
                     theme = ttheme_minimal(
                       core = list(fg_params = list(cex = 0.65)),
                       colhead = list(fg_params = list(cex = 0.7, fontface = "bold"),
                                      bg_params = list(fill = "grey92"))))

xt_page <- arrangeGrob(
  textGrob("Cross-tabulation: physical (C1) × demographic (C3) cluster",
           gp = gpar(fontface = "bold", fontsize = 13)),
  textGrob("Cell counts. Diagonal alignment ≠ identity — both rows and columns are arbitrary labels.\nLook for off-diagonal mass: cells where physical and demographic types diverge.",
           gp = gpar(fontsize = 9, col = "grey35")),
  xt_grob,
  heights = unit.c(unit(0.5, "lines"), unit(1, "lines"), unit(1, "null"))
)

# ---- cover ----
cover <- ggplot() +
  annotate("text", x = 0, y = 1, hjust = 0, vjust = 1,
           label = "DC Cluster Packet · C1–C6",
           size = 9, fontface = "bold", color = "grey15") +
  annotate("text", x = 0, y = 0.85, hjust = 0, vjust = 1,
           label = "Six unsupervised typologies of the District at the 100 m hex scale.",
           size = 5, color = "grey35", fontface = "italic") +
  annotate("text", x = 0, y = 0.62, hjust = 0, vjust = 1,
           label = "Sections in order:
   C1   Physical microclimates (k-means, k = 5)
   C2   Built-environment / accessibility (k-means, k = 5)
   C3   Demographic types (k-means, k = 5)
   C4   Combined PCA + HDBSCAN (density-based)
   C5   SKATER — spatially-constrained, contiguous regions
   C6   Hierarchical Ward linkage (k = 5 and k = 8)
   Side-by-side comparison
   Cross-tabulation C1 × C3",
           size = 4, color = "grey25", lineheight = 1.3) +
  annotate("text", x = 0, y = 0.18, hjust = 0, vjust = 1,
           label = format(Sys.time(), "Generated %B %d, %Y"),
           size = 3.3, color = "grey45") +
  xlim(0, 1) + ylim(0, 1) +
  theme_void() + theme(plot.margin = margin(36, 36, 36, 36))

# ---- render ----
pdf_path <- file.path(out, "cluster_packet.pdf")
pdf(pdf_path, width = 11, height = 8.5, useDingbats = FALSE,
    title = "DC Cluster Packet")
print(cover)
print(make_full_page(cell_geo, "C1_k5",
                     "C1 · Physical microclimates (k = 5)",
                     "Elevation, slope, TRI, canopy 2011, impervious, air temperature, UHI.",
                     file.path(out, "cluster_C1_centroids_k5.csv")))
print(make_full_page(cell_geo, "C2_k5",
                     "C2 · Built-environment typology (k = 5)",
                     "Log distances + counts to grocery, metro, bus, pharmacy, farmers, liquor.",
                     file.path(out, "cluster_C2_centroids_k5.csv")))
print(make_full_page(cell_geo, "C3_k5",
                     "C3 · Demographic typology (k = 5)",
                     "Income, poverty, vehicle access, SNAP, race composition, density.",
                     file.path(out, "cluster_C3_centroids_k5.csv")))
print(make_full_page(cell_geo, "C4",
                     "C4 · PCA + HDBSCAN",
                     "Top PCs over physical + accessibility + demographic features. Cluster 0 = noise.",
                     file.path(out, "cluster_C4_centroids.csv")))
if (c5_present) {
  print(make_full_page(cell_geo, "C5",
                       "C5 · SKATER spatial regions",
                       "Queen-contiguity neighbours, multivariate dissimilarity.",
                       file.path(out, "cluster_C5_centroids.csv")))
} else {
  print(ggplot() +
          annotate("text", x = 0.5, y = 0.5,
                    label = "C5 — SKATER deferred\n\nFull-grid MST took >15 min and was killed.\nWill rerun on a coarsened (downsampled) mesh next.",
                    hjust = 0.5, vjust = 0.5, size = 5, color = "grey25") +
          xlim(0, 1) + ylim(0, 1) + theme_void() +
          labs(title = "C5 · SKATER spatial regions (deferred)"))
}
print(make_full_page(cell_geo, "C6_k5",
                     "C6 · Hierarchical Ward (k = 5)",
                     "Agglomerative, Ward linkage, Euclidean dissimilarity.",
                     ""))
print(six_panel)
grid.newpage(); grid.draw(xt_page)
dev.off()

cat("Wrote ", pdf_path, "\n", sep = "")
