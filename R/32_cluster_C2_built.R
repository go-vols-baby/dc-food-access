# Cluster C2: built-environment / accessibility typology.
#
# Inputs: distances to nearest amenities + buffer counts. Standardised k-means.
# Distances are log1p-transformed first because their distributions are
# heavy-tailed.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")

m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

dist_vars  <- c("d_grocery_m","d_metro_m","d_bus_m","d_pharm_m",
                "d_farmers_m","d_liquor_active_m")
count_vars <- c("n_grocery_800m","n_liquor_500m","n_metro_1km","n_bus_500m")
all_vars   <- c(dist_vars, count_vars)

X <- m |> select(cell_id, all_of(all_vars))
complete <- X |> filter(if_all(all_of(all_vars), ~ !is.na(.)))
cat("Cells fed into k-means: ", nrow(complete), " of ", nrow(X), "\n", sep = "")

scaled <- complete |>
  mutate(across(all_of(dist_vars), log1p)) |>
  select(all_of(all_vars)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

set.seed(42)
fit5 <- kmeans(scaled, centers = 5, nstart = 25, iter.max = 50)
fit7 <- kmeans(scaled, centers = 7, nstart = 25, iter.max = 50)

complete$cluster_k5 <- factor(fit5$cluster)
complete$cluster_k7 <- factor(fit7$cluster)

m_k <- m |> select(cell_id) |>
  left_join(complete |> select(cell_id, cluster_k5, cluster_k7), by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C2.csv"))

centroids5 <- complete |>
  group_by(cluster_k5) |>
  summarise(across(all_of(all_vars), ~ round(mean(.x, na.rm = TRUE), 1)),
            n_cells = n()) |>
  arrange(cluster_k5)
write_csv(centroids5, file.path(out, "cluster_C2_centroids_k5.csv"))
cat("\n--- C2 k=5 centroids (original units) ---\n")
print(centroids5)

hex_map <- hex |> left_join(m_k, by = "cell_id") |> st_transform(4326)
PAL5 <- c("1" = "#1f77b4", "2" = "#2ca02c", "3" = "#d62728",
          "4" = "#9467bd", "5" = "#ff7f0e")

p5 <- ggplot(hex_map) +
  geom_sf(aes(fill = cluster_k5), color = NA) +
  scale_fill_manual(values = PAL5, na.value = "grey92", name = "Cluster") +
  labs(title = "C2 · Built-environment typology (k = 5)",
       subtitle = "k-means on log distances + counts to grocery, metro, bus, pharmacy, farmers, liquor.",
       caption = "Source: DC Open Data — store, transit, pharmacy points.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

ggsave(file.path(out, "cluster_C2_k5_map.png"), p5,
       width = 9, height = 8, dpi = 150, bg = "white")

cat("\nWrote: output/cluster_C2_k5_map.png + centroids CSV\n")
