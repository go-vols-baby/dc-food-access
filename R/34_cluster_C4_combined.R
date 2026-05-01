# Cluster C4: combined typology via PCA → HDBSCAN.
# Inputs: physical + accessibility + demographic features (24 vars).
# Reduce to top PCs, then density-based clustering (allows non-spherical
# clusters and identifies outliers).

suppressPackageStartupMessages({
  for (p in c("dbscan")) if (!p %in% rownames(installed.packages()))
    install.packages(p, repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(here); library(dbscan)
})
source(here("R","_helpers.R"))

sp <- here("data","spatial"); pr <- here("data","processed"); out <- here("output")
m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson"))

phys <- c("elev_m","slope_deg","tri","canopy_pct_2011","P_IMPSURF",
          "AIRTEMP_MEAN","uhi_idx")
acc  <- c("d_grocery_m","d_metro_m","d_bus_m","d_pharm_m","d_farmers_m",
          "d_liquor_active_m","n_grocery_800m","n_liquor_500m",
          "n_metro_1km","n_bus_500m")
demo <- c("median_hh_income","pct_poverty","pct_no_veh","pct_snap",
          "pct_black","pct_hisp","pop_density_per_km2")

vars <- c(phys, acc, demo)

X <- m |> select(cell_id, all_of(vars)) |>
  filter(if_all(all_of(vars), ~ !is.na(.)))
cat("Cells fed in: ", nrow(X), " of ", nrow(m), "\n", sep = "")

scaled <- X |>
  select(all_of(vars)) |>
  mutate(across(all_of(c("d_grocery_m","d_metro_m","d_bus_m","d_pharm_m",
                          "d_farmers_m","d_liquor_active_m",
                          "median_hh_income","pop_density_per_km2")),
                log1p)) |>
  mutate(across(everything(), ~ as.numeric(scale(.x))))

pc <- prcomp(scaled, scale. = FALSE)
var_explained <- round(100 * cumsum(pc$sdev^2) / sum(pc$sdev^2), 1)
cat("PC variance explained (cumulative %): ",
    paste(var_explained[1:7], collapse = ", "), "\n", sep = "")

n_pcs <- which(var_explained >= 80)[1]
cat("Using ", n_pcs, " PCs to reach 80% variance.\n", sep = "")

scores <- pc$x[, 1:n_pcs]

set.seed(42)
hdb <- hdbscan(scores, minPts = 60)
cat("HDBSCAN clusters: ", length(unique(hdb$cluster[hdb$cluster > 0])),
    " (plus ", sum(hdb$cluster == 0), " noise cells)\n", sep = "")

X$cluster <- factor(hdb$cluster)

m_k <- m |> select(cell_id) |>
  left_join(X |> select(cell_id, cluster), by = "cell_id")
write_csv(m_k, file.path(pr, "hex_cluster_C4.csv"))

# centroids in original units
centroids <- X |>
  group_by(cluster) |>
  summarise(across(all_of(vars), ~ round(mean(.x, na.rm = TRUE), 2)),
            n_cells = n()) |>
  arrange(cluster)
write_csv(centroids, file.path(out, "cluster_C4_centroids.csv"))

cat("\n--- C4 cluster sizes ---\n")
print(X |> count(cluster))

hex_map <- hex |> left_join(m_k, by = "cell_id") |> st_transform(4326)
n_clust <- length(setdiff(unique(X$cluster), "0"))
PAL <- setNames(c("grey60", RColorBrewer::brewer.pal(max(3, n_clust), "Set2")[1:n_clust]),
                c("0", as.character(seq_len(n_clust))))

p <- ggplot(hex_map) +
  geom_sf(aes(fill = cluster), color = NA) +
  scale_fill_manual(values = PAL, na.value = "grey92",
                     name = "Cluster (0 = noise)") +
  labs(title = sprintf("C4 · Combined PCA + HDBSCAN typology (%d clusters + noise)", n_clust),
       subtitle = sprintf("Top %d PCs explaining %.0f%% of variance over physical + accessibility + demographic features.",
                           n_pcs, var_explained[n_pcs]),
       caption = "Sources: USGS, DC Open Data, ACS 2019-2023.") +
  theme_void(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "grey45"),
        legend.position = "right")

ggsave(file.path(out, "cluster_C4_map.png"), p,
       width = 9, height = 8, dpi = 150, bg = "white")
cat("\nWrote: output/cluster_C4_map.png\n")
