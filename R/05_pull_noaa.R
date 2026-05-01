suppressPackageStartupMessages({
  library(tidyverse); library(here)
})

raw_dir <- here("data","raw"); dir.create(raw_dir, recursive=TRUE, showWarnings=FALSE)

stations <- tribble(
  ~id,            ~name,
  "USW00013743",  "Reagan National (DCA)",
  "USW00093738",  "Dulles (IAD)"
)

cols <- c("station","date","element","value","mflag","qflag","sflag","obs_time")

pull_station <- function(id) {
  url <- sprintf("https://www.ncei.noaa.gov/pub/data/ghcn/daily/by_station/%s.csv.gz", id)
  gz <- file.path(raw_dir, paste0(id, ".csv.gz"))
  if (!file.exists(gz)) download.file(url, gz, mode = "wb", quiet = TRUE)
  read_csv(gz, col_names = cols, col_types = "ccciccccc",
           progress = FALSE) |>
    mutate(date = as.Date(as.character(date), "%Y%m%d"))
}

raw <- map_dfr(stations$id, pull_station) |>
  left_join(stations, by = c("station" = "id"))

daily <- raw |>
  filter(element %in% c("PRCP","TMAX","TMIN","SNOW","SNWD")) |>
  filter(qflag == "" | is.na(qflag)) |>
  select(station, name, date, element, value) |>
  pivot_wider(names_from = element, values_from = value) |>
  mutate(
    prcp_mm = PRCP / 10,
    tmax_c  = TMAX / 10,
    tmin_c  = TMIN / 10,
    snow_mm = SNOW,
    tmax_f  = tmax_c * 9/5 + 32,
    tmin_f  = tmin_c * 9/5 + 32
  ) |>
  select(station, name, date, prcp_mm, snow_mm, tmax_c, tmin_c, tmax_f, tmin_f)

write_csv(daily, file.path(raw_dir, "noaa_dc_daily.csv"))

annual <- daily |>
  mutate(yr = year(date)) |>
  group_by(name, yr) |>
  summarise(
    prcp_in_total = sum(prcp_mm, na.rm = TRUE) / 25.4,
    tmax_f_mean   = mean(tmax_f, na.rm = TRUE),
    tmin_f_mean   = mean(tmin_f, na.rm = TRUE),
    days_over_90  = sum(tmax_f >= 90, na.rm = TRUE),
    days_over_95  = sum(tmax_f >= 95, na.rm = TRUE),
    days_below_32 = sum(tmin_f <= 32, na.rm = TRUE),
    n_obs         = n(),
    .groups = "drop"
  )
write_csv(annual, file.path(raw_dir, "noaa_dc_annual.csv"))

message("NOAA pull complete. Daily rows: ", nrow(daily),
        ". Years covered: ", min(annual$yr), "–", max(annual$yr))
