# Cluster C5: spatially-constrained clustering via SKATER.
# Produces *contiguous* clusters that look like real neighborhoods.

suppressPackageStartupMessages({
  for (p in c("spdep")) if (!p %in% rownames(installed.packages()))
    install.packages(p, repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(here); library(spdep)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")
m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

vars <- c("elev_m","canopy_pct_2011","P_IMPSURF","AIRTEMP_MEAN",
          "median_hh_income","pct_poverty","pct_no_veh","pct_black",
          "d_grocery_m","d_metro_m","pop_density_per_km2")

joined <- hex |> left_join(m, by = "cell_id")
keep <- joined |> filter(if_all(all_of(vars), ~ !is.na(.)))
cat("Cells fed into SKATER: ", nrow(keep), " of ", nrow(joined), "\n", sep = "")

# build queen-contiguity neighbours
nb <- poly2nb(keep, queen = TRUE)
# drop islands (cells without neighbours)
no_neighbours <- which(card(nb) == 0)
if (length(no_neighbours)) {
  cat("Dropping ", length(no_neighbours), " disconnected cells.\n", sep = "")
  keep <- keep[-no_neighbours, ]
  nb <- poly2nb(keep, queen = TRUE)
}

# cost = standardised Euclidean
data_mat <- keep |> st_drop_geometry() |>
  select(all_of(vars)) |>
  mutate(median_hh_income = log1p(median_hh_income),
         pop_density_per_km2 = log1p(pop_density_per_km2),
         d_grocery_m = log1p(d_grocery_m),
         d_metro_m = log1p(d_metro_m)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

costs <- nbcosts(nb, data = data_mat)
nb_w  <- nb2listw(nb, glist = costs, style = "B")
mst   <- mstree(nb_w)

set.seed(42)
fit <- skater(mst[, 1:2], data_mat, ncuts = 6, method = "euclidean")
keep$cluster <- factor(fit$groups)

m_k <- m |> select(cell_id) |>
  left_join(keep |> st_drop_geometry() |> select(cell_id, cluster),
            by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C5.csv"))

cat("\n--- C5 cluster sizes ---\n")
print(keep |> st_drop_geometry() |> count(cluster))

centroids <- keep |> st_drop_geometry() |>
  group_by(cluster) |>
  summarise(across(all_of(vars), ~ round(mean(.x, na.rm = TRUE), 2)),
            n_cells = n()) |>
  arrange(cluster)
write_csv(centroids, file.path(out, "cluster_C5_centroids.csv"))

PAL <- setNames(RColorBrewer::brewer.pal(7, "Set1"),
                as.character(1:7))

p <- ggplot(hex |> left_join(m_k, by = "cell_id") |> st_transform(4326)) +
  geom_sf(aes(fill = cluster), color = NA) +
  scale_fill_manual(values = PAL, na.value = "grey92", name = "Region") +
  labs(title = "C5 · Spatially-constrained regions (SKATER, k = 7)",
       subtitle = "Queen-contiguity hex neighbours, multivariate dissimilarity, 6 cuts on minimum spanning tree.",
       caption = "Sources: ACS 2019-2023, DC Open Data, USGS.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

ggsave(file.path(out, "cluster_C5_map.png"), p,
       width = 9, height = 8, dpi = 150, bg = "white")
cat("\nWrote: output/cluster_C5_map.png\n")
