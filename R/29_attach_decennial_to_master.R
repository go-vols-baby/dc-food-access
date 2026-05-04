# Idempotent: attach decennial 2000/2010/2020 % Black to the hex master.
# Run once before the packet renders.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})

sp <- here("data","spatial"); pr <- here("data","processed")
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |> st_transform(4326)
m   <- read_csv(file.path(pr, "hex_master_v2.csv"), show_col_types = FALSE)

attach_year <- function(df, year) {
  col <- sprintf("pct_black_%d", year)
  if (col %in% names(df)) return(df)
  d <- read_sf(file.path(sp, sprintf("decennial_%d.geojson", year))) |>
    select(pct_black_alone)
  hx <- hex |>
    st_join(d, join = st_intersects, largest = TRUE) |>
    st_drop_geometry() |>
    select(cell_id, !!col := pct_black_alone)
  df |> left_join(hx, by = "cell_id")
}

m <- attach_year(m, 2000)
m <- attach_year(m, 2010)
m <- attach_year(m, 2020)
if (!"d_black_2000_2020" %in% names(m)) {
  m <- m |> mutate(d_black_2000_2020 = pct_black_2020 - pct_black_2000)
}
write_csv(m, file.path(pr, "hex_master_v2.csv"))

cat("master cols now: ", ncol(m), "\n")
cat("Have: ",
    paste(intersect(c("pct_black_2000","pct_black_2010","pct_black_2020",
                       "d_black_2000_2020"), names(m)), collapse = ", "), "\n")
