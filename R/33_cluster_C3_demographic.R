# Cluster C3: demographic typology (modern, ACS 2019-2023).
#
# Inputs: income, poverty, no-vehicle %, SNAP %, race composition,
# population density. Standardised k-means.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")

m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

demo_vars <- c("median_hh_income","pct_poverty","pct_no_veh","pct_snap",
               "pct_black","pct_hisp","pop_density_per_km2")

X <- m |> select(cell_id, all_of(demo_vars))
complete <- X |> filter(if_all(all_of(demo_vars), ~ !is.na(.)))
cat("Cells fed into k-means: ", nrow(complete), " of ", nrow(X), "\n", sep = "")

scaled <- complete |>
  mutate(median_hh_income = log1p(median_hh_income),
         pop_density_per_km2 = log1p(pop_density_per_km2)) |>
  select(all_of(demo_vars)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

set.seed(42)
fit5 <- kmeans(scaled, centers = 5, nstart = 25, iter.max = 50)
fit7 <- kmeans(scaled, centers = 7, nstart = 25, iter.max = 50)

complete$cluster_k5 <- factor(fit5$cluster)
complete$cluster_k7 <- factor(fit7$cluster)

m_k <- m |> select(cell_id) |>
  left_join(complete |> select(cell_id, cluster_k5, cluster_k7), by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C3.csv"))

centroids5 <- complete |>
  group_by(cluster_k5) |>
  summarise(across(all_of(demo_vars), ~ round(mean(.x, na.rm = TRUE), 2)),
            n_cells = n()) |>
  arrange(cluster_k5)
write_csv(centroids5, file.path(out, "cluster_C3_centroids_k5.csv"))
cat("\n--- C3 k=5 centroids (original units) ---\n")
print(centroids5)

hex_map <- hex |> left_join(m_k, by = "cell_id") |> st_transform(4326)
PAL5 <- c("1" = "#1f77b4", "2" = "#2ca02c", "3" = "#d62728",
          "4" = "#9467bd", "5" = "#ff7f0e")

p5 <- ggplot(hex_map) +
  geom_sf(aes(fill = cluster_k5), color = NA) +
  scale_fill_manual(values = PAL5, na.value = "grey92", name = "Cluster") +
  labs(title = "C3 · Demographic typology (k = 5)",
       subtitle = "k-means on income, poverty, vehicle access, SNAP, race composition, population density.",
       caption = "Source: ACS 2019-2023 5-year, areal-weighted to hex.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

ggsave(file.path(out, "cluster_C3_k5_map.png"), p5,
       width = 9, height = 8, dpi = 150, bg = "white")

cat("\nWrote: output/cluster_C3_k5_map.png + centroids CSV\n")
