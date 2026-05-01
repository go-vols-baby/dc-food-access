suppressPackageStartupMessages({
  library(tidyverse); library(here); library(scales); library(patchwork)
})

out <- here("output"); dir.create(out, showWarnings = FALSE)

trump1 <- as.Date("2017-01-20")
trump2 <- as.Date("2025-01-20")

# --- BBL: openings + closures by month -------------------------------------
bbl <- read_csv(here("data","raw","bbl.csv"),
                show_col_types = FALSE, progress = FALSE,
                guess_max = 50000)

bbl_m <- bbl |>
  transmute(issue = floor_date(LICENSE_ISSUE_DATE, "month"),
            end   = floor_date(LICENSE_END_DATE,   "month"),
            status = LICENSESTATUS,
            cat = LICENSECATEGORY)

opens <- bbl_m |> filter(!is.na(issue)) |>
  count(month = issue, name = "n") |> mutate(event = "Issued")

closes <- bbl_m |>
  filter(!is.na(end), end <= as.Date("2026-04-30"),
         status %in% c("CANCELLED","REVOKED","EXPIRED")) |>
  count(month = end, name = "n") |> mutate(event = "Ended")

flow <- bind_rows(opens, closes) |>
  filter(month >= as.Date("2011-01-01"))

p_bbl <- ggplot(flow, aes(month, n, color = event)) +
  geom_line(linewidth = 0.4, alpha = 0.45) +
  geom_smooth(se = FALSE, linewidth = 1, span = 0.15) +
  geom_vline(xintercept = c(trump1, trump2), linetype = "dashed",
             color = "grey25") +
  annotate("text", x = trump1, y = Inf, label = "  Trump I",
           hjust = 0, vjust = 1.4, size = 3.2, color = "grey25") +
  annotate("text", x = trump2, y = Inf, label = "  Trump II",
           hjust = 0, vjust = 1.4, size = 3.2, color = "grey25") +
  scale_color_manual(values = c("Issued" = "#2ca02c", "Ended" = "#d62728"),
                     name = NULL) +
  scale_y_continuous(labels = comma) +
  labs(title = "DC Basic Business Licenses — issuances vs. terminations",
       subtitle = "Monthly counts, all categories. Smoothed trend + raw line.",
       x = NULL, y = "Licenses",
       caption = "Source: DC FEEDS DCRA — Basic Business License") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot",
        legend.position = "top")

ggsave(file.path(out, "bbl_flows_monthly.png"), p_bbl,
       width = 11, height = 5.5, dpi = 150, bg = "white")

# --- BBL by category, post-Trump-2 vs prior 4 yrs -------------------------
window <- bbl |>
  filter(LICENSE_ISSUE_DATE >= as.Date("2021-01-20"),
         !is.na(LICENSECATEGORY)) |>
  mutate(era = if_else(LICENSE_ISSUE_DATE >= trump2,
                       "Trump-II (2025-01-20 →)",
                       "2021-01-20 → 2025-01-19"))

cat_top <- window |>
  count(LICENSECATEGORY, sort = TRUE) |>
  slice_max(n, n = 12) |>
  pull(LICENSECATEGORY)

p_cat <- window |>
  filter(LICENSECATEGORY %in% cat_top) |>
  count(era, LICENSECATEGORY) |>
  group_by(era) |>
  mutate(months = if_else(era == "Trump-II (2025-01-20 →)",
                          as.numeric(difftime(Sys.Date(), trump2, units="days"))/30.4,
                          as.numeric(difftime(trump2, as.Date("2021-01-20"), units="days"))/30.4),
         per_month = n / months) |>
  ungroup() |>
  ggplot(aes(per_month, fct_reorder(LICENSECATEGORY, per_month),
             fill = era)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = c("2021-01-20 → 2025-01-19" = "#7f7f7f",
                                "Trump-II (2025-01-20 →)" = "#1f77b4"),
                    name = NULL) +
  labs(title = "BBL issuances per month — Trump II vs. prior 4 years",
       subtitle = "Top 12 categories. Per-month rate normalises window length.",
       x = "Licenses issued per month", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(plot.title.position = "plot", legend.position = "top")

ggsave(file.path(out, "bbl_category_trump2.png"), p_cat,
       width = 10, height = 6, dpi = 150, bg = "white")

# --- NOAA: annual precip + heat days, Reagan ------------------------------
ann <- read_csv(here("data","raw","noaa_dc_annual.csv"),
                show_col_types = FALSE) |>
  filter(name == "Reagan National (DCA)", n_obs > 350) |>
  filter(yr >= 1948, yr <= 2025)

p_rain <- ggplot(ann, aes(yr, prcp_in_total)) +
  geom_col(fill = "#1f77b4", alpha = 0.7) +
  geom_smooth(method = "loess", span = 0.4, se = FALSE,
              color = "grey15", linewidth = 0.8) +
  labs(title = "DC annual rainfall, 1948–2025",
       subtitle = "Reagan National (DCA). Bars = total precip. Curve = LOESS trend.",
       x = NULL, y = "Inches",
       caption = "Source: NOAA GHCN-Daily station USW00013743") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot")

p_heat <- ann |>
  select(yr, `≥90°F` = days_over_90, `≥95°F` = days_over_95) |>
  pivot_longer(-yr, names_to = "thresh", values_to = "days") |>
  ggplot(aes(yr, days, color = thresh)) +
  geom_line(linewidth = 0.4, alpha = 0.5) +
  geom_smooth(method = "loess", span = 0.35, se = FALSE, linewidth = 1) +
  scale_color_manual(values = c("≥90°F" = "#ff7f0e", "≥95°F" = "#d62728"),
                     name = NULL) +
  labs(title = "DC hot days per year, 1948–2025",
       subtitle = "Days with daily max ≥ 90°F and ≥ 95°F (Reagan National).",
       x = NULL, y = "Days/year") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot", legend.position = "top")

p_climate <- p_rain / p_heat
ggsave(file.path(out, "noaa_climate_annual.png"), p_climate,
       width = 11, height = 8, dpi = 150, bg = "white")

# --- Summary numbers -------------------------------------------------------
era_summary <- ann |>
  mutate(era = case_when(
    yr <= 1977 ~ "1948–1977",
    yr <= 2007 ~ "1978–2007",
    yr <= 2025 ~ "2008–2025"
  )) |>
  group_by(era) |>
  summarise(across(c(prcp_in_total, tmax_f_mean, days_over_90, days_over_95),
                   ~ round(mean(.x, na.rm=TRUE), 1)))
cat("\n--- DC climate by era (Reagan) ---\n")
print(era_summary)

bbl_era <- bbl |>
  filter(!is.na(LICENSE_ISSUE_DATE)) |>
  mutate(era = case_when(
    LICENSE_ISSUE_DATE < trump1                                      ~ "Pre-Trump-I",
    LICENSE_ISSUE_DATE >= trump1 & LICENSE_ISSUE_DATE < as.Date("2021-01-20") ~ "Trump-I (2017-2021)",
    LICENSE_ISSUE_DATE >= as.Date("2021-01-20") & LICENSE_ISSUE_DATE < trump2 ~ "Biden (2021-2025)",
    LICENSE_ISSUE_DATE >= trump2                                      ~ "Trump-II (2025→)"
  )) |>
  count(era) |>
  mutate(era = factor(era, levels = c("Pre-Trump-I","Trump-I (2017-2021)",
                                      "Biden (2021-2025)","Trump-II (2025→)")))
cat("\n--- BBL issuances by era ---\n")
print(bbl_era)

cat("\nWrote:\n  output/bbl_flows_monthly.png\n  output/bbl_category_trump2.png\n  output/noaa_climate_annual.png\n")
