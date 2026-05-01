suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})

g <- read_sf(here("data","spatial","grocery_stores.geojson")) |>
  st_drop_geometry()

present_cols <- grep("^PRESENT[0-9]+$", names(g), value = TRUE)
year_of <- function(x) {
  n <- as.integer(sub("PRESENT","", x))
  ifelse(n < 50, 2000 + n, 1900 + n)
}
years <- year_of(present_cols)

cat("PRESENT columns in dataset (", length(present_cols), "):\n", sep = "")
print(tibble(col = present_cols, year = years) |> arrange(year))

active <- map_int(present_cols, ~ sum(tolower(as.character(g[[.x]])) %in%
                                       c("yes","y","1","true"), na.rm = TRUE))
active_tbl <- tibble(year = years, n_active = active) |> arrange(year)
cat("\nActive grocery store count per snapshot year:\n")
print(active_tbl)

p <- ggplot(active_tbl, aes(year, n_active)) +
  geom_col(fill = "#2ca02c") +
  geom_text(aes(label = n_active), vjust = -0.4, size = 3.2, color = "grey25") +
  scale_x_continuous(breaks = active_tbl$year) +
  annotate("rect", xmin = 2018.5, xmax = 2021.5, ymin = 0, ymax = Inf,
           fill = "grey60", alpha = 0.25) +
  annotate("text", x = 2020, y = max(active_tbl$n_active) * 0.95,
           label = "no survey", color = "grey30", size = 3.5) +
  labs(
    title = "Active DC grocery stores by city-snapshot year",
    subtitle = "PRESENT_yy = Yes count per snapshot. 2019–2021 not surveyed.",
    x = NULL, y = "Stores flagged active",
    caption = "Source: DC Open Data — Grocery Store Locations"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.x = element_blank(),
        axis.text.x = element_text(angle = 45, hjust = 1),
        plot.title.position = "plot")

ggsave(here("output","grocery_active_by_year.png"),
       p, width = 10, height = 5, dpi = 150, bg = "white")
cat("\nWrote output/grocery_active_by_year.png\n")
