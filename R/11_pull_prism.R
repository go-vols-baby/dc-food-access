suppressPackageStartupMessages({
  if (!"prism" %in% rownames(installed.packages()))
    install.packages("prism", repos = "https://cloud.r-project.org")
  if (!"terra" %in% rownames(installed.packages()))
    install.packages("terra", repos = "https://cloud.r-project.org")
  if (!"exactextractr" %in% rownames(installed.packages()))
    install.packages("exactextractr", repos = "https://cloud.r-project.org")
  library(tidyverse); library(sf); library(here); library(prism)
  library(terra); library(exactextractr)
})

prism_dir <- here("data","raw","prism"); dir.create(prism_dir, recursive=TRUE, showWarnings=FALSE)
prism_set_dl_dir(prism_dir)

years <- 1981:2025
months <- 1:12

# Pull monthly precipitation
get_prism_monthlys(type = "ppt", years = years, mon = months,
                   keepZip = FALSE)

# Get DC tracts to extract values
acs <- read_sf(here("data","spatial","acs_tract_2023.geojson"))

stk_files <- pd_to_file(prism_archive_subset("ppt", "monthly",
                                              years = years, mon = months,
                                              resolution = "4km"))
r <- terra::rast(stk_files)

# Extract mean precip per tract per month
mat <- exactextractr::exact_extract(r, acs, fun = "mean", progress = TRUE)
names(mat) <- pd_get_date(prism_archive_subset("ppt","monthly",
                                               years=years, mon=months,
                                               resolution = "4km"))

tract_monthly <- bind_cols(
  acs |> st_drop_geometry() |> select(GEOID),
  as_tibble(mat)
) |>
  pivot_longer(-GEOID, names_to = "month", values_to = "ppt_mm") |>
  mutate(month = as.Date(paste0(month,"-01")))

write_csv(tract_monthly, here("data","raw","prism_tract_monthly_ppt_mm.csv"))

# Annual totals + 5-yr rolling mean per tract
tract_annual <- tract_monthly |>
  mutate(yr = lubridate::year(month)) |>
  group_by(GEOID, yr) |>
  summarise(ppt_mm_total = sum(ppt_mm), .groups = "drop") |>
  mutate(ppt_in_total = ppt_mm_total / 25.4)

write_csv(tract_annual, here("data","raw","prism_tract_annual_ppt.csv"))

message("PRISM pull complete. Tracts: ", n_distinct(tract_monthly$GEOID),
        ". Months: ", n_distinct(tract_monthly$month))
