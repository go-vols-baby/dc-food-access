suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})

out <- here("output"); dir.create(out, showWarnings = FALSE)

# ------------------------------------------------------------------ data
comp <- read_sf(here("data","spatial","tract_composite.geojson")) |>
  st_drop_geometry() |>
  filter(!is.na(HSEI), !is.na(pct_poverty), !is.na(dist_grocery_km),
         !is.na(pct_no_veh)) |>
  mutate(
    pct_black = pop_black_nhE / pop_totalE,
    pct_white = pop_white_nhE / pop_totalE,
    pct_hisp  = pop_hispE     / pop_totalE,
    income_q  = ntile(median_hh_incomeE, 4),
    income_q_lab = factor(income_q, 1:4,
       c("Q1 lowest income","Q2","Q3","Q4 highest income")),
    food_band = cut(dist_grocery_km, breaks = c(-Inf, 0.5, 1.5, Inf),
                    labels = c("≤0.5 km","0.5–1.5 km",">1.5 km")),
    noveh_band = cut(pct_no_veh, breaks = c(-Inf, 0.15, 0.4, Inf),
                     labels = c("<15% no veh","15–40% no veh",">40% no veh")),
    black_band = cut(pct_black, breaks = c(-Inf, 0.2, 0.5, Inf),
                     labels = c("<20% Black","20–50% Black",">50% Black"))
  )

# Attach ward via spatial join
acs_geom <- read_sf(here("data","spatial","tract_composite.geojson")) |>
  select(GEOID)
wards <- read_sf(here("data","spatial","wards_2022.geojson")) |>
  select(WARD = NAME) |>
  st_make_valid()

ward_lookup <- st_join(st_centroid(acs_geom), wards, join = st_intersects) |>
  st_drop_geometry() |>
  distinct(GEOID, WARD)

comp <- comp |> left_join(ward_lookup, by = "GEOID") |>
  mutate(WARD = coalesce(WARD, "Other"))

# ----------------------------------------------------------- academic theme
theme_dc <- function(base_size = 11) {
  theme_minimal(base_size = base_size, base_family = "sans") +
    theme(
      plot.title       = element_text(face = "bold", size = rel(1.18),
                                      margin = margin(b = 4)),
      plot.subtitle    = element_text(color = "grey35", size = rel(0.95),
                                      margin = margin(b = 12)),
      plot.caption     = element_text(color = "grey45", size = rel(0.78),
                                      hjust = 1, margin = margin(t = 12)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(color = "grey92", linewidth = 0.35),
      axis.line.x      = element_line(color = "grey25", linewidth = 0.35),
      axis.ticks.x     = element_line(color = "grey25", linewidth = 0.35),
      axis.ticks.length = unit(3, "pt"),
      axis.text        = element_text(color = "grey20"),
      axis.title       = element_text(color = "grey25", size = rel(0.92)),
      legend.position  = "top",
      legend.justification = "left",
      legend.key       = element_blank(),
      legend.title     = element_text(size = rel(0.85), color = "grey25"),
      legend.text      = element_text(size = rel(0.85), color = "grey25"),
      strip.text       = element_text(face = "bold", size = rel(0.92),
                                      hjust = 0, color = "grey15"),
      strip.background = element_blank(),
      plot.margin      = margin(14, 18, 12, 14)
    )
}

ACCENT  <- "#0d3a66"    # deep navy
WARM    <- "#b94a48"    # muted brick
NEUTRAL <- "grey80"
HIGHLIGHT_LINE <- "grey25"

cap_src <- "Sources: ACS 2019–2023 5-yr · DC Heat Sensitivity Exposure Index 2018 · DC Open Data — Grocery Stores."

# Spearman + linear fit summary as a top-line annotation
fit_lab <- function(x, y) {
  rho <- suppressWarnings(cor(x, y, method = "spearman", use = "complete.obs"))
  sprintf("Spearman ρ = %.2f   ·   n = %d", rho, sum(complete.cases(x, y)))
}

# ============================================================ plot factory

scatter_base <- function(d) {
  ggplot(d, aes(pct_poverty, HSEI)) +
    scale_x_continuous(labels = percent_format(accuracy = 1),
                       limits = c(0, NA), expand = expansion(c(0, 0.04))) +
    scale_y_continuous(limits = c(NA, NA), expand = expansion(0.04)) +
    labs(x = "Share of population in poverty",
         y = "Heat Sensitivity Exposure Index")
}

# 1. headline
p1 <- scatter_base(comp) +
  geom_point(color = ACCENT, alpha = 0.55, size = 2.2) +
  geom_smooth(method = "lm", se = TRUE, color = HIGHLIGHT_LINE,
              fill = "grey85", linewidth = 0.6) +
  annotate("text", x = 0, y = max(comp$HSEI, na.rm = TRUE),
           label = fit_lab(comp$pct_poverty, comp$HSEI),
           hjust = 0, vjust = 1, size = 3.2, color = "grey30") +
  labs(title = "Heat sensitivity rises with poverty across DC tracts",
       subtitle = "Each point is a census tract. Linear fit ± 95% CI.",
       caption = cap_src) +
  theme_dc()

# 2. headline + bubble for grocery distance
p2 <- scatter_base(comp) +
  geom_point(aes(size = dist_grocery_km, color = pct_no_veh), alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, color = HIGHLIGHT_LINE, linewidth = 0.6) +
  scale_color_viridis_c(option = "plasma", labels = percent_format(accuracy = 1),
                        name = "Households without vehicle") +
  scale_size_continuous(range = c(0.6, 7), name = "km to nearest grocery") +
  labs(title = "The compounded burden",
       subtitle = "Bubble size = walking distance to a grocery store. Color = vehicle-less households.",
       caption = cap_src) +
  theme_dc() + theme(legend.box = "vertical")

# 3. small-multiples-by-spotlight (8 plots — 1 per ward, others muted)
spotlight <- function(d, group_col, group_val, title) {
  ggplot(d, aes(pct_poverty, HSEI)) +
    geom_point(data = d |> filter(.data[[group_col]] != group_val),
               color = NEUTRAL, alpha = 0.35, size = 1.4) +
    geom_point(data = d |> filter(.data[[group_col]] == group_val),
               color = ACCENT, alpha = 0.95, size = 2.4) +
    geom_smooth(data = d |> filter(.data[[group_col]] == group_val),
                method = "lm", se = FALSE, color = HIGHLIGHT_LINE,
                linewidth = 0.5) +
    annotate("text", x = 0, y = max(d$HSEI, na.rm = TRUE),
             label = sprintf("n = %d   ·   median pov %.0f%%",
                             sum(d[[group_col]] == group_val, na.rm = TRUE),
                             100 * median(d$pct_poverty[d[[group_col]] == group_val],
                                          na.rm = TRUE)),
             hjust = 0, vjust = 1, size = 2.7, color = "grey30") +
    scale_x_continuous(labels = percent_format(accuracy = 1), limits = c(0, NA)) +
    labs(title = title, x = NULL, y = NULL) +
    theme_dc(9) +
    theme(plot.title = element_text(size = rel(1.0), face = "bold"),
          plot.subtitle = element_blank())
}

ward_levels <- comp |> count(WARD, sort = TRUE) |>
  filter(WARD != "Other", !is.na(WARD)) |> pull(WARD)
ward_plots <- map(ward_levels, ~ spotlight(comp, "WARD", .x, .x))
p_wards <- wrap_plots(ward_plots, ncol = 4) +
  plot_annotation(
    title = "Heat × poverty, ward by ward",
    subtitle = "Each panel highlights one ward; other tracts are shown muted for context.",
    caption = cap_src,
    theme = theme_dc()
  )

# 4. spotlight by income quartile
inc_levels <- levels(comp$income_q_lab)
inc_plots <- map(inc_levels, ~ spotlight(comp, "income_q_lab", .x, .x))
p_inc <- wrap_plots(inc_plots, ncol = 2) +
  plot_annotation(
    title = "Heat × poverty, by income quartile",
    subtitle = "Tracts split into four equal-count income groups.",
    caption = cap_src,
    theme = theme_dc()
  )

# 5. spotlight by no-vehicle band
nov_plots <- map(levels(comp$noveh_band),
                 ~ spotlight(comp, "noveh_band", .x, .x))
p_nov <- wrap_plots(nov_plots, ncol = 3) +
  plot_annotation(
    title = "The transit-dependence dimension",
    subtitle = "Tracts grouped by share of households without a vehicle.",
    caption = cap_src,
    theme = theme_dc()
  )

# 6. spotlight by grocery distance band
food_plots <- map(levels(comp$food_band),
                  ~ spotlight(comp, "food_band", .x, .x))
p_food <- wrap_plots(food_plots, ncol = 3) +
  plot_annotation(
    title = "Distance to grocery — three bands",
    subtitle = "Tracts within walking range, intermediate, and over a mile from a grocery store.",
    caption = cap_src,
    theme = theme_dc()
  )

# 7. spotlight by Black population share
race_plots <- map(levels(comp$black_band),
                  ~ spotlight(comp, "black_band", .x, .x))
p_race <- wrap_plots(race_plots, ncol = 3) +
  plot_annotation(
    title = "Heat × poverty, by tract racial composition",
    subtitle = "Spotlight by the share of non-Hispanic Black residents.",
    caption = cap_src,
    theme = theme_dc()
  )

# 8. marginal density chart on the headline
mar_x <- ggplot(comp, aes(pct_poverty)) +
  geom_density(fill = ACCENT, color = NA, alpha = 0.45) +
  scale_x_continuous(labels = percent_format(accuracy = 1)) +
  labs(x = NULL, y = NULL) +
  theme_void()
mar_y <- ggplot(comp, aes(HSEI)) +
  geom_density(fill = ACCENT, color = NA, alpha = 0.45) +
  coord_flip() +
  labs(x = NULL, y = NULL) +
  theme_void()
p_marg <- (mar_x + plot_spacer() + plot_layout(widths = c(4,1))) /
  (p1 + mar_y + plot_layout(widths = c(4,1))) +
  plot_layout(heights = c(1, 4)) +
  plot_annotation(theme = theme_dc())

# 9. distribution overlay — high vs low burden tracts
overlay <- comp |>
  mutate(group = if_else(burden >= median(burden, na.rm=TRUE),
                         "Top half (most-burdened tracts)",
                         "Bottom half"))
p_density <- overlay |>
  pivot_longer(c(pct_poverty, HSEI, dist_grocery_km, pct_no_veh),
               names_to = "var", values_to = "value") |>
  mutate(var = recode(var,
    pct_poverty = "Poverty share",
    HSEI = "Heat Sensitivity Exposure Index",
    dist_grocery_km = "km to nearest grocery",
    pct_no_veh = "Households without vehicle")) |>
  ggplot(aes(value, fill = group, color = group)) +
  geom_density(alpha = 0.4, linewidth = 0.5) +
  facet_wrap(~ var, scales = "free", ncol = 2) +
  scale_fill_manual(values = c(NEUTRAL, ACCENT), name = NULL) +
  scale_color_manual(values = c("grey60", ACCENT), name = NULL) +
  labs(title = "Distributions: top-half vs bottom-half burden tracts",
       subtitle = "Tracts split at the median composite-burden score.",
       x = NULL, y = "Density",
       caption = cap_src) +
  theme_dc()

# 10. cover page — one big number block
cover <- ggplot() +
  annotate("text", x = 0, y = 1, hjust = 0, vjust = 1,
           label = "DC Food Access · Heat · Poverty",
           size = 9, fontface = "bold", color = "grey15") +
  annotate("text", x = 0, y = 0.84, hjust = 0, vjust = 1,
           label = "Tract-level relationships across Washington, DC",
           size = 5.5, color = "grey35", fontface = "italic") +
  annotate("text", x = 0, y = 0.62, hjust = 0, vjust = 1,
           label = paste0(
"Each plot in this packet shows the same axes — heat sensitivity (y) by poverty share (x).
The first views are headline charts. The remainder hold the axes constant and spotlight
one subset of tracts at a time, with all other tracts faded for context. This avoids the
visual fragmentation of small-multiple facets while still letting one slice of the data
speak at a time."),
           size = 4.0, color = "grey25", lineheight = 1.25) +
  annotate("text", x = 0, y = 0.18, hjust = 0, vjust = 1,
           label = format(Sys.Date(), "Generated %B %Y"),
           size = 3.5, color = "grey40") +
  annotate("text", x = 0, y = 0.13, hjust = 0, vjust = 1,
           label = cap_src, size = 3.0, color = "grey50") +
  xlim(0, 1) + ylim(0, 1) +
  theme_void() +
  theme(plot.margin = margin(36, 36, 36, 36))

# ============================================================ render PDF
pdf_path <- file.path(out, "heat_poverty_packet.pdf")
pdf(pdf_path, width = 9.5, height = 7, useDingbats = FALSE,
    title = "DC Food Access — Heat × Poverty Packet")
print(cover)
print(p1)
print(p_marg)
print(p2)
print(p_density)
print(p_wards)
print(p_inc)
print(p_food)
print(p_nov)
print(p_race)
dev.off()

cat("Wrote ", pdf_path, "\n", sep = "")

# also export the headline as a high-DPI PNG for the explorer
ggsave(file.path(out, "heat_poverty_headline.png"), p2,
       width = 9.5, height = 6, dpi = 200, bg = "white")
