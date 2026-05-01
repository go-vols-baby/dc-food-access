# EDA packet: multi-page PDF of time series, distributions, and summary
# stats across the project's data sources. Designed for a one-sitting read.
#
# Sections:
#   I.   Climate (NOAA + PRISM): yearly + monthly time series, dual axes.
#   II.  Built environment: grocery presence, liquor cancellations, BBL,
#        311 service requests.
#   III. Hex master table v0: distributions of every numeric feature.
#   IV.  Summary statistics tables.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales)
  library(patchwork); library(gridExtra); library(grid)
})
source(here("R","_helpers.R"))
source(here("R","_paths.R"))

sp <- here("data","spatial")
rw <- here("data","raw")
pr <- here("data","processed")
out <- here("output"); dir.create(out, showWarnings = FALSE)

# convenience for source captions
src <- function(x) paste0("Source: ", x)

# ============================================================================
# I. CLIMATE
# ============================================================================

noaa_d <- read_csv(file.path(rw, "noaa_dc_daily.csv"),  show_col_types = FALSE)
noaa_a <- read_csv(file.path(rw, "noaa_dc_annual.csv"), show_col_types = FALSE)

reagan <- noaa_a |>
  filter(name == "Reagan National (DCA)", n_obs > 350,
         yr >= 1942, yr <= 2025)

# 1. Annual rainfall + LOWESS + decade means
p_rain <- ggplot(reagan, aes(yr, prcp_in_total)) +
  geom_col(fill = ACCENT, alpha = 0.65, width = 0.85) +
  geom_smooth(method = "loess", span = 0.35, se = FALSE,
              color = "grey15", linewidth = 0.7) +
  geom_hline(yintercept = mean(reagan$prcp_in_total),
             linetype = "dotted", color = "grey45") +
  scale_x_continuous(breaks = seq(1945, 2025, by = 5)) +
  scale_y_continuous(labels = label_number(suffix = " in")) +
  labs(title = "DC annual rainfall, 1942 – 2025",
       subtitle = "Bars: total inches at Reagan National. Curve: LOESS smoothing. Dotted line: 84-yr mean.",
       x = NULL, y = NULL,
       caption = src("NOAA GHCN-Daily, station USW00013743 (Reagan National).")) +
  theme_dc()

# 2. Hot days dual axis: ≥90F (left) and ≥95F (right)
p_heat <- reagan |>
  ggplot(aes(yr)) +
  geom_col(aes(y = days_over_90), fill = "#ff7f0e", alpha = 0.65, width = 0.85) +
  geom_smooth(aes(y = days_over_90), method = "loess", span = 0.4,
              se = FALSE, color = "grey15", linewidth = 0.7) +
  geom_smooth(aes(y = days_over_95 * 4), method = "loess", span = 0.4,
              se = FALSE, color = WARM, linewidth = 0.6, linetype = "dashed") +
  scale_x_continuous(breaks = seq(1945, 2025, by = 5)) +
  scale_y_continuous(name = "Days ≥ 90°F",
                     sec.axis = sec_axis(~ . / 4, name = "Days ≥ 95°F")) +
  labs(title = "DC hot days per year, 1942 – 2025",
       subtitle = "Bars: ≥90°F days. Solid LOESS = 90°F. Dashed LOESS (right axis) = ≥95°F.",
       x = NULL,
       caption = src("NOAA GHCN-Daily, Reagan National.")) +
  theme_dc() +
  theme(axis.title.y.right = element_text(color = WARM),
        axis.text.y.right  = element_text(color = WARM))

# 3. Mean tmax / tmin dual on same panel
p_temps <- reagan |>
  pivot_longer(c(tmax_f_mean, tmin_f_mean), names_to = "stat", values_to = "f") |>
  mutate(stat = recode(stat, tmax_f_mean = "Mean daily max",
                              tmin_f_mean = "Mean daily min")) |>
  ggplot(aes(yr, f, color = stat)) +
  geom_line(alpha = 0.45, linewidth = 0.4) +
  geom_smooth(method = "loess", span = 0.35, se = FALSE, linewidth = 0.9) +
  scale_color_manual(values = c("Mean daily max" = "#d62728",
                                 "Mean daily min" = "#1f77b4"), name = NULL) +
  scale_x_continuous(breaks = seq(1945, 2025, by = 5)) +
  scale_y_continuous(labels = label_number(suffix = "°F")) +
  labs(title = "DC daily temperature trends, 1942 – 2025",
       subtitle = "Annual mean of daily max and daily min temperatures, with LOESS smoothing.",
       x = NULL, y = NULL,
       caption = src("NOAA GHCN-Daily, Reagan National.")) +
  theme_dc()

# 4. Dual-axis: rainfall vs heat days
scl <- max(reagan$prcp_in_total, na.rm=TRUE) / max(reagan$days_over_90, na.rm=TRUE)
p_dual <- reagan |>
  ggplot(aes(yr)) +
  geom_col(aes(y = prcp_in_total), fill = ACCENT, alpha = 0.55, width = 0.85) +
  geom_line(aes(y = days_over_90 * scl), color = "#ff7f0e",
            linewidth = 0.6, alpha = 0.55) +
  geom_smooth(aes(y = days_over_90 * scl), method = "loess", span = 0.35,
              se = FALSE, color = "#a04404", linewidth = 1.1) +
  scale_x_continuous(breaks = seq(1945, 2025, by = 5)) +
  scale_y_continuous(
    name = "Annual rainfall (in)",
    sec.axis = sec_axis(~ . / scl, name = "Days ≥ 90°F")
  ) +
  labs(title = "DC rainfall and heat together",
       subtitle = "Blue bars: total annual precip. Orange line: count of ≥90°F days (right axis).",
       x = NULL,
       caption = src("NOAA GHCN-Daily, Reagan National.")) +
  theme_dc() +
  theme(axis.title.y.right = element_text(color = "#a04404"),
        axis.text.y.right  = element_text(color = "#a04404"),
        axis.title.y.left  = element_text(color = ACCENT),
        axis.text.y.left   = element_text(color = ACCENT))

# 5. PRISM citywide annual mean across tracts
prism_a <- read_csv(file.path(rw, "prism_tract_annual_ppt.csv"),
                    show_col_types = FALSE) |>
  group_by(yr) |>
  summarise(ppt_in_mean = mean(ppt_in_total, na.rm = TRUE),
            ppt_in_min  = min(ppt_in_total, na.rm = TRUE),
            ppt_in_max  = max(ppt_in_total, na.rm = TRUE),
            .groups = "drop")

p_prism <- ggplot(prism_a, aes(yr, ppt_in_mean)) +
  geom_ribbon(aes(ymin = ppt_in_min, ymax = ppt_in_max),
              fill = ACCENT, alpha = 0.18) +
  geom_line(color = ACCENT, linewidth = 0.7) +
  geom_point(color = ACCENT, size = 1.4) +
  scale_x_continuous(breaks = seq(1980, 2025, by = 5)) +
  scale_y_continuous(labels = label_number(suffix = " in")) +
  labs(title = "PRISM annual rainfall over DC, 1981 – 2025",
       subtitle = "Line: across-tract mean. Band: tract min/max.",
       x = NULL, y = NULL,
       caption = src("PRISM Climate Group, monthly 4 km grids, aggregated to DC tracts.")) +
  theme_dc()

# ============================================================================
# II. BUILT ENVIRONMENT TIME SERIES
# ============================================================================

# Grocery store count by snapshot year
grocery <- read_sf(file.path(sp, "grocery_stores.geojson")) |>
  st_drop_geometry()
present_cols <- grep("^PRESENT[0-9]+$", names(grocery), value = TRUE)
year_of <- function(x) {
  n <- as.integer(sub("PRESENT","", x))
  ifelse(n < 50, 2000 + n, 1900 + n)
}
years <- year_of(present_cols)

active <- map_int(present_cols, ~ sum(tolower(as.character(grocery[[.x]])) %in%
                                        c("yes","y","1","true"), na.rm = TRUE))
groc_a <- tibble(yr = years, n = active)

p_grocery <- ggplot(groc_a, aes(yr, n)) +
  geom_col(fill = "#2ca02c", alpha = 0.85) +
  geom_text(aes(label = n), vjust = -0.4, size = 3, color = "grey25") +
  annotate("rect", xmin = 2018.5, xmax = 2021.5, ymin = 0, ymax = Inf,
           fill = "grey70", alpha = 0.3) +
  annotate("text", x = 2020, y = max(groc_a$n) * 0.95,
           label = "no survey\n2019–2021", color = "grey25", size = 3) +
  scale_x_continuous(breaks = c(1990, 1995, 2000, 2005, 2008:2018, 2022:2025)) +
  labs(title = "Active DC grocery stores per snapshot, 1990 – 2025",
       subtitle = "Counts with PRESENT_yy = Yes. The 2019 – 2021 gap is unsurveyed.",
       x = NULL, y = "Stores flagged active",
       caption = src("DC Open Data — Grocery Store Locations.")) +
  theme_dc() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# Liquor cancellations monthly with annotations
ms_to_date <- function(x) as.Date(as.POSIXct(as.numeric(x)/1000,
                                              origin="1970-01-01", tz="UTC"))
liq_end <- read_sf(file.path(sp, "liquor_cancelled.geojson")) |>
  st_drop_geometry() |>
  mutate(cancel_date = ms_to_date(CANCELLATION_DATE))

liq_m <- liq_end |>
  filter(!is.na(cancel_date)) |>
  mutate(month = floor_date(cancel_date, "month"),
         is_food_drink = str_detect(toupper(coalesce(TYPE, "")),
                                    "REST|TAVERN|HOTEL|CLUB|BAR|NIGHT")) |>
  count(month, is_food_drink) |>
  mutate(group = if_else(is_food_drink, "Food / drink venue",
                                         "Other"))

p_liq <- ggplot(liq_m, aes(month, n, fill = group)) +
  geom_col(width = 28) +
  scale_fill_manual(values = c("Food / drink venue" = WARM,
                                "Other" = NEUTRAL), name = NULL) +
  scale_x_date(date_breaks = "3 months", date_labels = "%b\n%Y") +
  labs(title = "DC liquor licence cancellations by month, 2022 – 2025",
       subtitle = "467 records. Bars stacked by venue type.",
       x = NULL, y = "Cancellations / month",
       caption = src("DC Open Data — Liquor License Cancellations.")) +
  theme_dc()
p_liq <- annotate_eras(p_liq, label_size = 2.8)

# 311 by service code over months 2024-2025 - top 8 categories
sr24_path <- dc_path("spatial", "sr_311_2024.geojson.gz")
sr25_path <- dc_path("spatial", "sr_311_2025.geojson.gz")
make_sr <- function(p) {
  if (file.exists(p)) sf::read_sf(paste0("/vsigzip/", p)) |> st_drop_geometry()
  else NULL
}
sr_all <- bind_rows(make_sr(sr24_path), make_sr(sr25_path))
sc_col <- intersect(c("SERVICECODEDESCRIPTION","SERVICE_CODE_DESCRIPTION"),
                    names(sr_all))[1]
date_col <- intersect(c("ADDDATE","ADD_DATE","INSPECTIONDATE"), names(sr_all))[1]
if (length(sc_col) && length(date_col) && nrow(sr_all)) {
  sr_all <- sr_all |>
    transmute(month = floor_date(as.Date(.data[[date_col]]), "month"),
              code = .data[[sc_col]]) |>
    filter(!is.na(month), month >= as.Date("2024-01-01"),
           month <= as.Date("2025-12-31"))
  top_codes <- sr_all |> count(code, sort = TRUE) |> head(8) |> pull(code)
  sr_top <- sr_all |> filter(code %in% top_codes) |>
    count(month, code)
  p_sr <- ggplot(sr_top, aes(month, n, color = code)) +
    geom_line(linewidth = 0.7) +
    geom_point(size = 1.4) +
    scale_color_brewer(palette = "Set2", name = NULL) +
    scale_x_date(date_breaks = "3 months", date_labels = "%b\n%Y") +
    labs(title = "DC 311 service requests, top 8 categories",
         subtitle = "Monthly counts, 2024 – 2025.",
         x = NULL, y = "Requests / month",
         caption = src("DC Open Data — Service Requests.")) +
    theme_dc() +
    theme(legend.text = element_text(size = rel(0.75)))
} else {
  p_sr <- ggplot() + theme_void() +
    labs(title = "311 (skipped — column names not matched)")
}

# BBL category mix (all-time, snapshot caveat)
bbl_path <- dc_path("raw","bbl.csv.gz")
if (file.exists(bbl_path)) {
  bbl <- read_csv(bbl_path, show_col_types = FALSE, progress = FALSE,
                  guess_max = 50000)
  bbl_top <- bbl |>
    filter(!is.na(LICENSECATEGORY)) |>
    count(LICENSECATEGORY, sort = TRUE) |>
    head(15)
  p_bbl <- ggplot(bbl_top,
                  aes(n, fct_reorder(LICENSECATEGORY, n))) +
    geom_col(fill = ACCENT, alpha = 0.85) +
    geom_text(aes(label = scales::comma(n)), hjust = -0.1, size = 3,
              color = "grey25") +
    scale_x_continuous(labels = comma, expand = expansion(c(0.02, 0.20))) +
    labs(title = "Currently active DC business licences, top 15 categories",
         subtitle = "Snapshot caveat: this is the live DCRA Feeds dataset. Renewal cycle masks history.",
         x = NULL, y = NULL,
         caption = src("DC FEEDS DCRA — Basic Business Licenses (260,837 records).")) +
    theme_dc() +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(color = "grey92", linewidth = 0.3))
} else {
  p_bbl <- ggplot() + theme_void()
}

# ============================================================================
# III. HEX MASTER DISTRIBUTIONS
# ============================================================================

m <- read_csv(file.path(pr, "hex_master_v0.csv"), show_col_types = FALSE)

dist_panel <- function(df, vars, fmt = identity, n_bins = 40,
                        title, subtitle) {
  long <- df |>
    select(all_of(vars)) |>
    pivot_longer(everything(), names_to = "variable", values_to = "value") |>
    filter(!is.na(value))
  ggplot(long, aes(value)) +
    geom_histogram(bins = n_bins, fill = ACCENT, color = "white",
                   linewidth = 0.15) +
    facet_wrap(~ variable, scales = "free", ncol = 2) +
    scale_x_continuous(labels = fmt) +
    labs(title = title, subtitle = subtitle, x = NULL, y = "Cells") +
    theme_dc()
}

p_demo <- dist_panel(m,
  vars = c("median_hh_income","pct_poverty","pct_no_veh","pct_snap",
           "pct_black","pct_hisp","pop_density_per_km2"),
  title = "Demographic features per hex cell",
  subtitle = "Areal-weighted from ACS 2019 – 2023 5-yr tracts.")

p_heat_dist <- dist_panel(m,
  vars = c("HSEI","HSI","HEI","P_TREECOVER","P_IMPSURF","AIRTEMP_MEAN","uhi_idx"),
  title = "Heat features per hex cell",
  subtitle = "DC Heat Sensitivity Exposure Index 2018 + Urban Tree Canopy 2020.")

p_canopy <- dist_panel(m,
  vars = c("canopy_pct_2011","canopy_pct_2015",
           "canopy_change_11_20","canopy_change_15_20","canopy_change_06_20"),
  title = "Tree canopy per hex cell",
  subtitle = "Block-group level percentages and pp changes between snapshots.")

p_dist_d <- dist_panel(m,
  vars = c("d_grocery_m","d_metro_m","d_bus_m","d_farmers_m",
           "d_pharm_m","d_liquor_active_m","d_liquor_cancelled_m"),
  title = "Distance to nearest amenity (m)",
  subtitle = "From hex centroid.")

p_buf <- dist_panel(m,
  vars = c("n_grocery_500m","n_grocery_800m","n_liquor_500m",
           "n_liquor_cancelled_500m","n_metro_1km","n_bus_500m"),
  title = "Counts within buffer radius",
  subtitle = "Per hex centroid. Buffer radii vary by amenity.")

# ============================================================================
# IV. SUMMARY STATISTICS
# ============================================================================

stats_table <- function(df, vars) {
  df |>
    select(all_of(vars)) |>
    pivot_longer(everything(), names_to = "variable", values_to = "v") |>
    group_by(variable) |>
    summarise(
      n = sum(!is.na(v)),
      pct_na = round(100 * mean(is.na(v)), 1),
      min  = round(min(v, na.rm = TRUE), 2),
      q1   = round(quantile(v, 0.25, na.rm = TRUE), 2),
      med  = round(median(v, na.rm = TRUE), 2),
      mean = round(mean(v, na.rm = TRUE), 2),
      q3   = round(quantile(v, 0.75, na.rm = TRUE), 2),
      max  = round(max(v, na.rm = TRUE), 2),
      sd   = round(sd(v, na.rm = TRUE), 2)
    ) |>
    arrange(variable)
}

numeric_vars <- m |>
  select(where(is.numeric), -cell_id) |>
  names()
stats_tbl <- stats_table(m, numeric_vars)
write_csv(stats_tbl, file.path(out, "hex_master_v0_stats.csv"))

stats_grob <- gridExtra::tableGrob(stats_tbl,
  rows = NULL,
  theme = ttheme_minimal(
    core = list(fg_params = list(cex = 0.55), bg_params = list(fill = c("white","grey97"))),
    colhead = list(fg_params = list(cex = 0.6, fontface = "bold"),
                   bg_params = list(fill = "grey92"))
  )
)
title_grob <- textGrob("Summary statistics — hex master table v0",
                       gp = gpar(fontsize = 13, fontface = "bold"))
sub_grob   <- textGrob("All numeric features. n = number of non-NA cells; sd = standard deviation.",
                       gp = gpar(fontsize = 9, col = "grey35"))
p_stats <- arrangeGrob(title_grob, sub_grob, stats_grob,
                       heights = unit.c(unit(0.4, "lines"),
                                         unit(0.6, "lines"),
                                         unit(1, "null")))

# ============================================================================
# COVER + RENDER
# ============================================================================

cover <- ggplot() +
  annotate("text", x = 0, y = 1, hjust = 0, vjust = 1,
           label = "DC Project — EDA Packet",
           size = 9, fontface = "bold", color = "grey15") +
  annotate("text", x = 0, y = 0.86, hjust = 0, vjust = 1,
           label = "Climate, built environment, and the hex master table v0.",
           size = 5, color = "grey35", fontface = "italic") +
  annotate("text", x = 0, y = 0.65, hjust = 0, vjust = 1,
           label = paste0(
"Sections in order:
   I.   Climate (NOAA, PRISM)
   II.  Built environment (groceries, liquor, BBL, 311)
   III. Hex master table v0 distributions
   IV.  Summary statistics

The hex grid has 5,336 cells at 100 m apothem. Most variables come from
the existing ACS, DC Open Data, and NOAA pulls already in the project."),
           size = 4, color = "grey25", lineheight = 1.3) +
  annotate("text", x = 0, y = 0.18, hjust = 0, vjust = 1,
           label = format(Sys.time(), "Generated %B %d, %Y · %H:%M"),
           size = 3.3, color = "grey45") +
  xlim(0, 1) + ylim(0, 1) +
  theme_void() +
  theme(plot.margin = margin(36, 36, 36, 36))

pdf_path <- file.path(out, "eda_packet.pdf")
pdf(pdf_path, width = 11, height = 8.5, useDingbats = FALSE,
    title = "DC Project — EDA Packet")
print(cover)
print(p_rain)
print(p_temps)
print(p_heat)
print(p_dual)
print(p_prism)
print(p_grocery)
print(p_liq)
print(p_sr)
print(p_bbl)
print(p_demo)
print(p_heat_dist)
print(p_canopy)
print(p_dist_d)
print(p_buf)
grid.newpage(); grid.draw(p_stats)
dev.off()

cat("\nWrote ", pdf_path, "\n", sep = "")
cat("Pages: 16. Stats CSV: output/hex_master_v0_stats.csv\n")
