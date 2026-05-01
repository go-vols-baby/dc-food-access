# Diagnostic visuals + numeric summary for the hex master table v0.
# Goal: verify the join landed sensibly before adding more data.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(patchwork); library(scales)
})

sp <- here("data","spatial"); out <- here("output")
hex <- read_sf(file.path(sp, "hex_grid_100m_features_v0.geojson"))

ACCENT <- "#0d3a66"

theme_dc <- function(base = 10) {
  theme_void(base_size = base) +
    theme(plot.title = element_text(face = "bold", color = "grey15"),
          plot.subtitle = element_text(color = "grey45", size = rel(0.85)),
          legend.position = "bottom",
          legend.key.height = unit(6, "pt"),
          legend.key.width  = unit(28, "pt"))
}

panel <- function(d, var, title, sub, pal = "viridis", fmt = identity) {
  ggplot(d) +
    geom_sf(aes(fill = .data[[var]]), color = NA) +
    scale_fill_viridis_c(option = pal, na.value = "grey92",
                         labels = fmt) +
    labs(title = title, subtitle = sub, fill = NULL) +
    theme_dc()
}

p1 <- panel(hex, "median_hh_income", "Median household income",
            "Areal-weighted from ACS tracts. NA = not reported.",
            fmt = dollar)
p2 <- panel(hex, "HSEI", "Heat sensitivity exposure",
            "DC HSEI 2018, areal-weighted to hex. NA = sentinel-value tract.")
p3 <- panel(hex, "canopy_pct_2011", "Tree canopy % (2011)",
            "DC Urban Tree Canopy. Block-group level, areal-weighted.",
            pal = "G", fmt = label_percent(scale = 1, accuracy = 1))
p4 <- ggplot(hex) +
  geom_sf(aes(fill = canopy_change_11_20), color = NA) +
  scale_fill_gradient2(low = "#b94a48", mid = "grey92", high = "#2ca02c",
                       midpoint = 0, na.value = "grey92",
                       labels = label_number(suffix = " pp")) +
  labs(title = "Canopy change 2011 → 2020",
       subtitle = "Red = lost canopy. Green = gained.",
       fill = NULL) +
  theme_dc()
p5 <- panel(hex, "d_grocery_m", "Distance to nearest grocery (m)",
            "Walking proxy. >800 m ≈ outside ½-mile threshold.")
p6 <- panel(hex, "n_liquor_500m", "Liquor licences within 500 m",
            "Active licences only.",
            pal = "B")

dash <- (p1 + p2) / (p3 + p4) / (p5 + p6) +
  plot_annotation(title = "Hex master table v0 — diagnostic dashboard",
                  subtitle = "5,336 cells, 100 m apothem.",
                  theme = theme(plot.title = element_text(face = "bold")))

ggsave(file.path(out, "hex_diagnostics_v0.png"),
       dash, width = 11, height = 14, dpi = 130, bg = "white")

cat("Wrote output/hex_diagnostics_v0.png\n")

# numerical summary
m <- read_csv(here("data","processed","hex_master_v0.csv"), show_col_types = FALSE)
cat("\nCanopy 2011 (pct cells with canopy >= 30%): ",
    round(100 * mean(m$canopy_pct_2011 >= 30, na.rm = TRUE), 1), "%\n", sep = "")
cat("Cells that LOST >=5pp canopy 2011-2020: ",
    sum(m$canopy_change_11_20 <= -5, na.rm = TRUE), "\n", sep = "")
cat("Cells that GAINED >=5pp canopy 2011-2020: ",
    sum(m$canopy_change_11_20 >=  5, na.rm = TRUE), "\n", sep = "")
cat("UHI index range: ",
    paste(round(range(m$uhi_idx, na.rm = TRUE), 2), collapse = " to "), "\n", sep = "")
cat("Cells beyond 800m of nearest grocery: ",
    sum(m$d_grocery_m > 800), " (",
    round(100 * mean(m$d_grocery_m > 800), 1), "%)\n", sep = "")
