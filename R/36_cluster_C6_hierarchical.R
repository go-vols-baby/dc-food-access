# Cluster C6: agglomerative hierarchical clustering with Ward linkage.
# Produces a dendrogram + cuts at k = 5 and k = 8 for comparison.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork); library(ggdendro)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")
m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

vars <- c("elev_m","canopy_pct_2011","P_IMPSURF","AIRTEMP_MEAN",
          "median_hh_income","pct_poverty","pct_no_veh","pct_black",
          "d_grocery_m","d_metro_m","pop_density_per_km2")

X <- m |> select(cell_id, all_of(vars)) |>
  filter(if_all(all_of(vars), ~ !is.na(.)))

scaled <- X |>
  mutate(median_hh_income = log1p(median_hh_income),
         pop_density_per_km2 = log1p(pop_density_per_km2),
         d_grocery_m = log1p(d_grocery_m),
         d_metro_m = log1p(d_metro_m)) |>
  select(all_of(vars)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

# subsample for the dendrogram only (full 4700 is too dense to render legibly)
set.seed(42)
sub_idx <- sample(seq_len(nrow(scaled)), 600)
d_sub  <- dist(scaled[sub_idx, ])
hc_sub <- hclust(d_sub, method = "ward.D2")

# full clustering for assignment
d_full  <- dist(scaled)
hc_full <- hclust(d_full, method = "ward.D2")

X$cluster_k5 <- factor(cutree(hc_full, k = 5))
X$cluster_k8 <- factor(cutree(hc_full, k = 8))

m_k <- m |> select(cell_id) |>
  left_join(X |> select(cell_id, cluster_k5, cluster_k8), by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C6.csv"))

cat("--- C6 k=5 sizes ---\n"); print(X |> count(cluster_k5))
cat("--- C6 k=8 sizes ---\n"); print(X |> count(cluster_k8))

# dendrogram
dd <- ggdendro::dendro_data(hc_sub, type = "rectangle")
p_dd <- ggplot(segment(dd)) +
  geom_segment(aes(x = x, y = y, xend = xend, yend = yend),
               linewidth = 0.25, color = "grey25") +
  geom_hline(yintercept = sort(hc_sub$height, decreasing = TRUE)[5],
             linetype = "dashed", color = "#d62728", linewidth = 0.4) +
  annotate("text", x = 0, y = sort(hc_sub$height, decreasing = TRUE)[5] + 0.4,
           hjust = 0, size = 3, color = "#d62728", label = "k = 5 cut") +
  labs(title = "C6 · Hierarchical clustering dendrogram (Ward linkage)",
       subtitle = "600-cell random subsample for legibility. Dashed line: k = 5 height.",
       x = NULL, y = "Ward height") +
  theme_dc() + theme(axis.text.x = element_blank())

PAL5 <- c("1" = "#1f77b4", "2" = "#2ca02c", "3" = "#d62728",
          "4" = "#9467bd", "5" = "#ff7f0e")
PAL8 <- c(PAL5, "6" = "#8c564b", "7" = "#17becf", "8" = "#bcbd22")

map_k5 <- hex |> left_join(m_k, by = "cell_id") |> st_transform(4326)

p_k5 <- ggplot(map_k5) +
  geom_sf(aes(fill = cluster_k5), color = NA) +
  scale_fill_manual(values = PAL5, na.value = "grey92", name = "Cluster") +
  labs(title = "C6 · Hierarchical Ward (k = 5)") +
  theme_void(base_size = 10) +
  theme(plot.title = element_text(face = "bold"))

p_k8 <- ggplot(map_k5) +
  geom_sf(aes(fill = cluster_k8), color = NA) +
  scale_fill_manual(values = PAL8, na.value = "grey92", name = "Cluster") +
  labs(title = "C6 · Hierarchical Ward (k = 8)") +
  theme_void(base_size = 10) +
  theme(plot.title = element_text(face = "bold"))

dash <- (p_dd) / (p_k5 + p_k8) +
  plot_layout(heights = c(1, 1.4))
ggsave(file.path(out, "cluster_C6_dashboard.png"), dash,
       width = 12, height = 11, dpi = 150, bg = "white")
cat("Wrote: output/cluster_C6_dashboard.png\n")
