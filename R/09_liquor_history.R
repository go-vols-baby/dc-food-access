suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(scales); library(patchwork)
})

out <- here("output"); dir.create(out, showWarnings = FALSE)
trump1 <- as.Date("2017-01-20")
trump2 <- as.Date("2025-01-20")
covid  <- as.Date("2020-03-15")

active <- read_sf(here("data","spatial","liquor_licenses.geojson")) |>
  st_drop_geometry() |> as_tibble()
ended  <- read_sf(here("data","spatial","liquor_cancelled.geojson")) |>
  st_drop_geometry() |> as_tibble()

ms_to_date <- function(x) as.Date(as.POSIXct(as.numeric(x)/1000,
                                              origin="1970-01-01", tz="UTC"))

ended <- ended |>
  mutate(cancel_date = ms_to_date(CANCELLATION_DATE),
         created     = ms_to_date(CREATED))

cat("Cancellation date range: ",
    format(min(ended$cancel_date, na.rm=TRUE)), " to ",
    format(max(ended$cancel_date, na.rm=TRUE)), "\n", sep="")
cat("Cancellations with valid date: ", sum(!is.na(ended$cancel_date)),
    " of ", nrow(ended), "\n", sep="")

# --- Cancellations by month ----------------------------------------------
ended_m <- ended |>
  filter(!is.na(cancel_date), cancel_date >= as.Date("2010-01-01")) |>
  mutate(month = floor_date(cancel_date, "month"),
         is_restaurant = str_detect(toupper(TYPE %||% ""),
                                    "REST|TAVERN|HOTEL|CLUB|BAR|NIGHT"))

flow <- ended_m |>
  count(month, is_restaurant) |>
  mutate(group = if_else(is_restaurant, "Food/drink venue",
                                        "Other (off-prem, etc.)"))

p1 <- ggplot(flow, aes(month, n, fill = group)) +
  geom_col(width = 28) +
  geom_vline(xintercept = c(trump1, covid, trump2), linetype = "dashed",
             color = "grey25") +
  annotate("text", x = trump1, y = Inf, label = " Trump I",
           hjust = 0, vjust = 1.4, size = 3.2, color = "grey25") +
  annotate("text", x = covid,  y = Inf, label = " COVID",
           hjust = 0, vjust = 1.4, size = 3.2, color = "grey25") +
  annotate("text", x = trump2, y = Inf, label = " Trump II",
           hjust = 0, vjust = 1.4, size = 3.2, color = "grey25") +
  scale_fill_manual(values = c("Food/drink venue" = "#d62728",
                               "Other (off-prem, etc.)" = "#7f7f7f"),
                    name = NULL) +
  labs(title = "DC liquor licence cancellations by month",
       subtitle = "Real cancellation dates from DC Open Data (467 records).",
       x = NULL, y = "Cancellations / month",
       caption = "Source: DC Open Data — Liquor License Cancellations") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot", legend.position = "top")

ggsave(file.path(out, "liquor_cancellations_monthly.png"),
       p1, width = 11, height = 5.5, dpi = 150, bg = "white")

# --- Cumulative active vs lost over time --------------------------------
active <- active |>
  mutate(created = ms_to_date(CREATED),
         expir   = ms_to_date(EXPIRATION_DATE))

# Use CREATED as opening proxy (when it entered GIS), with caveat
events <- bind_rows(
  active |> transmute(date = created, kind = "Opened (GIS-created)"),
  ended  |> transmute(date = cancel_date, kind = "Cancelled")
) |> filter(!is.na(date), date >= as.Date("2010-01-01"))

cum <- events |>
  arrange(date) |>
  mutate(month = floor_date(date, "month")) |>
  count(month, kind) |>
  pivot_wider(names_from = kind, values_from = n, values_fill = 0) |>
  arrange(month) |>
  mutate(net = `Opened (GIS-created)` - Cancelled,
         cum_net = cumsum(net))

p2 <- ggplot(cum, aes(month, cum_net)) +
  geom_area(fill = "#1f77b4", alpha = 0.6) +
  geom_line(color = "#0d3a66", linewidth = 0.6) +
  geom_vline(xintercept = c(trump1, covid, trump2), linetype = "dashed",
             color = "grey25") +
  labs(title = "Cumulative net liquor licences (created − cancelled)",
       subtitle = "CREATED is when DC GIS first listed the licence — proxy, not original issue.",
       x = NULL, y = "Net cumulative licences",
       caption = "Source: DC Open Data — Liquor Licenses (active + cancelled)") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot")

ggsave(file.path(out, "liquor_cumulative.png"),
       p2, width = 11, height = 5, dpi = 150, bg = "white")

# --- Restaurant cancellations by ward, post-Trump-2 -----------------
ward_split <- ended |>
  filter(!is.na(cancel_date)) |>
  mutate(era = case_when(
    cancel_date < trump1                            ~ "Pre-2017",
    cancel_date >= trump1 & cancel_date < covid     ~ "Trump-I (pre-COVID)",
    cancel_date >= covid  & cancel_date < as.Date("2021-06-01") ~ "COVID 2020-21",
    cancel_date < trump2                            ~ "2021-2024",
    TRUE                                            ~ "Trump-II 2025+"
  )) |>
  count(MAR_WARD, era) |>
  filter(!is.na(MAR_WARD), MAR_WARD != "")

p3 <- ggplot(ward_split,
             aes(x = factor(era, levels = c("Pre-2017","Trump-I (pre-COVID)",
                                            "COVID 2020-21","2021-2024",
                                            "Trump-II 2025+")),
                 y = n, fill = MAR_WARD)) +
  geom_col() +
  scale_fill_brewer(palette = "Set2", name = "Ward") +
  labs(title = "Liquor cancellations by era × ward",
       subtitle = "Stacked counts from real cancellation dates.",
       x = NULL, y = "Cancelled licences") +
  theme_minimal(base_size = 11) +
  theme(plot.title.position = "plot",
        axis.text.x = element_text(angle = 20, hjust = 1))

ggsave(file.path(out, "liquor_cancellations_ward_era.png"),
       p3, width = 10, height = 5.5, dpi = 150, bg = "white")

# --- Era summary ---------------------------------------------------
era <- ended |>
  filter(!is.na(cancel_date), cancel_date >= as.Date("2010-01-01")) |>
  mutate(era = case_when(
    cancel_date < trump1                            ~ "1. Pre-Trump-I (2010 → Jan 2017)",
    cancel_date < covid                             ~ "2. Trump-I pre-COVID",
    cancel_date < as.Date("2021-06-01")             ~ "3. COVID 2020-21",
    cancel_date < trump2                            ~ "4. 2021-2024",
    TRUE                                            ~ "5. Trump-II 2025+"
  )) |>
  group_by(era) |>
  summarise(
    n_cancellations = n(),
    n_food_drink = sum(str_detect(toupper(TYPE %||% ""),
                                  "REST|TAVERN|HOTEL|CLUB|BAR|NIGHT"), na.rm=TRUE),
    .groups = "drop"
  )

cat("\n--- Liquor cancellations by era ---\n")
print(era)

cat("\nWrote:\n  output/liquor_cancellations_monthly.png\n",
    "  output/liquor_cumulative.png\n",
    "  output/liquor_cancellations_ward_era.png\n", sep="")
