# Decennial Census 2000, 2010, 2020 at DC tract level via tidycensus.
# No NHGIS signup needed; uses the existing CENSUS_API_KEY from .Renviron.
#
# Variables aim for cross-decade comparability: total population, race,
# Hispanic origin, owner / renter housing units, with the slight cosmetic
# variable-name shifts the Census uses across decades reconciled to one
# tidy schema.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(tidycensus)
})

sp <- here("data","spatial"); dir.create(sp, recursive = TRUE, showWarnings = FALSE)
pr <- here("data","processed"); dir.create(pr, recursive = TRUE, showWarnings = FALSE)

vars_2000 <- c(pop_total = "P001001",
               pop_white_alone = "P003003",
               pop_black_alone = "P003004",
               pop_hispanic    = "P004002",
               hu_total        = "H003001",
               hu_owner        = "H004002",
               hu_renter       = "H004003")

vars_2010 <- c(pop_total = "P001001",
               pop_white_alone = "P003002",
               pop_black_alone = "P003003",
               pop_hispanic    = "P004003",
               hu_total        = "H003001",
               hu_owner        = "H004002",
               hu_renter       = "H004003")

vars_2020 <- c(pop_total = "P1_001N",
               pop_white_alone = "P1_003N",
               pop_black_alone = "P1_004N",
               pop_hispanic    = "P2_002N",
               hu_total        = "H1_001N",
               hu_owner        = NA_character_,
               hu_renter       = NA_character_)

safe_div <- function(num_col, den_col, df) {
  if (!num_col %in% names(df) || !den_col %in% names(df))
    return(rep(NA_real_, nrow(df)))
  100 * df[[num_col]] / df[[den_col]]
}

pull_year <- function(yr, vars, sumfile) {
  vars <- vars[!is.na(vars)]
  out <- get_decennial(geography = "tract", state = "DC",
                        year = yr, variables = vars,
                        sumfile = sumfile, geometry = TRUE,
                        output = "wide") |>
    st_transform(4326) |>
    mutate(year = yr)
  out$pct_white_alone <- safe_div("pop_white_alone", "pop_total", out)
  out$pct_black_alone <- safe_div("pop_black_alone", "pop_total", out)
  out$pct_hispanic    <- safe_div("pop_hispanic",    "pop_total", out)
  out$pct_owner       <- safe_div("hu_owner",        "hu_total",  out)
  out
}

cat("Pulling 2000 SF1...\n")
d2000 <- pull_year(2000, vars_2000, sumfile = "sf1")
st_write(d2000, file.path(sp, "decennial_2000.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

cat("Pulling 2010 SF1...\n")
d2010 <- pull_year(2010, vars_2010, sumfile = "sf1")
st_write(d2010, file.path(sp, "decennial_2010.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

cat("Pulling 2020 PL 94-171...\n")
d2020 <- pull_year(2020, vars_2020, sumfile = "pl")
st_write(d2020, file.path(sp, "decennial_2020.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

# panel-style long table joining everything
long <- bind_rows(
  d2000 |> st_drop_geometry() |> mutate(year = 2000),
  d2010 |> st_drop_geometry() |> mutate(year = 2010),
  d2020 |> st_drop_geometry() |> mutate(year = 2020)
)
write_csv(long, file.path(pr, "decennial_panel_2000_2020.csv"))

cat("\n--- Decennial panel ---\n")
print(long |>
        group_by(year) |>
        summarise(n_tracts = n(),
                  pop_total = sum(pop_total, na.rm = TRUE),
                  median_pct_black = round(median(pct_black_alone, na.rm = TRUE), 1),
                  median_pct_white = round(median(pct_white_alone, na.rm = TRUE), 1),
                  median_pct_hispanic = round(median(pct_hispanic, na.rm = TRUE), 1)))

cat("\nWrote decennial geojsons + panel CSV.\n")
