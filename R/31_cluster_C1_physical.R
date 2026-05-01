# Cluster C1: physical microclimates of DC.
#
# Inputs (per 100 m hex cell): elevation, slope, terrain ruggedness, mean
# canopy 2011, % impervious, AIRTEMP_MEAN, UHI index. Standardised, k-means.
#
# Output: typology map, centroid table, cluster assignment per cell.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")

m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

phys_vars <- c("elev_m","slope_deg","tri",
               "canopy_pct_2011","P_IMPSURF","AIRTEMP_MEAN","uhi_idx")
X <- m |> select(cell_id, all_of(phys_vars))

complete <- X |> filter(if_all(all_of(phys_vars), ~ !is.na(.)))
cat("Cells fed into k-means: ", nrow(complete), " of ", nrow(X), "\n", sep = "")

scaled <- complete |>
  select(all_of(phys_vars)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

# choose k via elbow + silhouette intuition; we'll preview k = 5 and 7
set.seed(42)
fit5 <- kmeans(scaled, centers = 5, nstart = 25, iter.max = 50)
fit7 <- kmeans(scaled, centers = 7, nstart = 25, iter.max = 50)

complete$cluster_k5 <- factor(fit5$cluster)
complete$cluster_k7 <- factor(fit7$cluster)

m_k <- m |> select(cell_id) |>
  left_join(complete |> select(cell_id, cluster_k5, cluster_k7),
            by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C1.csv"))

# centroid table (k=5, in original units for interpretability)
centroids5 <- complete |>
  group_by(cluster_k5) |>
  summarise(across(all_of(phys_vars), ~ round(mean(.x, na.rm = TRUE), 2)),
            n_cells = n()) |>
  arrange(cluster_k5)
write_csv(centroids5, file.path(out, "cluster_C1_centroids_k5.csv"))
cat("\n--- C1 k=5 centroids (original units) ---\n")
print(centroids5)

# Map
hex_map <- hex |>
  left_join(m_k, by = "cell_id") |>
  st_transform(4326)

PAL5 <- c("1" = "#1f77b4", "2" = "#2ca02c", "3" = "#d62728",
          "4" = "#9467bd", "5" = "#ff7f0e")
PAL7 <- c("1" = "#1f77b4", "2" = "#2ca02c", "3" = "#d62728",
          "4" = "#9467bd", "5" = "#ff7f0e", "6" = "#8c564b", "7" = "#17becf")

p5 <- ggplot(hex_map) +
  geom_sf(aes(fill = cluster_k5), color = NA) +
  scale_fill_manual(values = PAL5, na.value = "grey92", name = "Cluster") +
  labs(title = "C1 · Physical microclimates (k = 5)",
       subtitle = "k-means on standardised elevation, slope, TRI, canopy 2011, impervious,\nair temperature, urban heat island index.",
       caption = "Sources: USGS 3DEP DEM, DC UTC 2020, DC Heat Sensitivity Index 2018.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

p7 <- ggplot(hex_map) +
  geom_sf(aes(fill = cluster_k7), color = NA) +
  scale_fill_manual(values = PAL7, na.value = "grey92", name = "Cluster") +
  labs(title = "C1 · Physical microclimates (k = 7)",
       subtitle = "Same features, finer typology.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

ggsave(file.path(out, "cluster_C1_k5_map.png"), p5,
       width = 9, height = 8, dpi = 150, bg = "white")
ggsave(file.path(out, "cluster_C1_k7_map.png"), p7,
       width = 9, height = 8, dpi = 150, bg = "white")

cat("\nWrote:\n  output/cluster_C1_k5_map.png\n  output/cluster_C1_k7_map.png\n",
    "  output/cluster_C1_centroids_k5.csv\n  data/processed/hex_cluster_C1.csv\n",
    sep = "")
