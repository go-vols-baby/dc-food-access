# Web-size versions of the headline maps for README.md and the project site.
# Reuses the packet's cartographic style (river mask, neighborhood callouts).

suppressPackageStartupMessages({ library(tidyverse); library(here) })
source(here("paper","cluster_packets","_setup.R"))
source(here("paper","cluster_packets","_pages.R"))
source(here("R","_cluster_names.R"))

fig <- here("figures"); dir.create(fig, showWarnings = FALSE)
pr  <- here("data","processed")

save_web <- function(p, name, w = 8.5, h = 5.6)
  ggsave(file.path(fig, paste0(name, ".png")), p, width = w, height = h,
         dpi = 110, bg = "white")

clusters <- tribble(
  ~file,              ~system,  ~name,
  "hex_cluster_C1.csv", "C1_k5", "cluster_C1_physical",
  "hex_cluster_C2.csv", "C2_k5", "cluster_C2_access",
  "hex_cluster_C3.csv", "C3_k5", "cluster_C3_demographic",
  "hex_cluster_C4.csv", "C4",    "cluster_C4_combined",
  "hex_cluster_C6.csv", "C6_k5", "cluster_C6_hierarchical"
)

pwalk(clusters, \(file, system, name) {
  pg <- make_cluster_page(file.path(pr, file), system, label = name, insight = "")
  save_web(pg$map, name)
  write_csv(pg$tab, file.path(fig, paste0(name, "_table.csv")))
})

save_web(make_variable_page(
  var = "d_grocery_m", label = "Distance to nearest grocery store",
  insight = "",
  palette = scale_fill_viridis_c(option = "mako", direction = -1, na.value = "white",
                                 labels = function(x) sprintf("%.0f m", x)),
  fmt = function(x) sprintf("%.0f m", x))$map, "grocery_distance")

save_web(make_variable_page(
  var = "HSEI", label = "Heat Sensitivity Exposure Index",
  insight = "",
  palette = scale_fill_viridis_c(option = "inferno", direction = -1, na.value = "white",
                                 labels = function(x) sprintf("%.2f", x)),
  fmt = function(x) sprintf("%.2f", x))$map, "heat_sensitivity")
