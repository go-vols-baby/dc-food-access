# Add historical-baseline race and tenure features to the hex master.
# Each decennial block layer is areal-interpolated to hex cells.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here)
})

sp <- here("data","spatial"); pr <- here("data","processed")
hex <- read_sf(file.path(sp, "hex_grid_100m.geojson")) |>
  st_transform(26985)

areal_to_hex <- function(blocks, vars) {
  blocks <- blocks |> st_transform(26985) |> st_make_valid()
  joined <- suppressWarnings(
    st_join(hex |> select(cell_id), blocks[vars],
            join = st_intersects, largest = TRUE)
  )
  st_drop_geometry(joined) |> as_tibble()
}

b40 <- read_sf(file.path(sp, "historical", "1940_census_DC_Joined",
                          list.files(file.path(sp, "historical","1940_census_DC_Joined"),
                                      "\\.shp$")[1]))
# 1940: tot_oc_int = total occupied; non_w_int = non-white occupied
b40 <- b40 |>
  mutate(across(c(tot_oc_int, non_w_int, tot_d_unit, owner_occ, no_bath),
                ~ suppressWarnings(as.numeric(as.character(.x))))) |>
  mutate(pct_nonwhite_1940 =
           if_else(is.finite(tot_oc_int) & tot_oc_int > 0,
                    100 * non_w_int / tot_oc_int, NA_real_),
         pct_owner_1940 =
           if_else(is.finite(tot_d_unit) & tot_d_unit > 0,
                    100 * owner_occ / tot_d_unit, NA_real_),
         pct_no_bath_1940 =
           if_else(is.finite(tot_d_unit) & tot_d_unit > 0,
                    100 * no_bath / tot_d_unit, NA_real_))
hex40 <- areal_to_hex(b40, c("pct_nonwhite_1940","pct_owner_1940","pct_no_bath_1940"))

b70 <- read_sf(file.path(sp, "historical", "1970_census_blocks_joined",
                          list.files(file.path(sp, "historical","1970_census_blocks_joined"),
                                      "\\.shp$")[1]))
# 1970: per_nonw or nonwhite_p; whte_own_p; crowd_per
b70 <- b70 |>
  mutate(across(c(nonwhite_p, whte_own_p, crowd_per),
                ~ suppressWarnings(as.numeric(as.character(.x))))) |>
  rename(pct_nonwhite_1970 = nonwhite_p,
         pct_white_owner_1970 = whte_own_p,
         pct_crowded_1970 = crowd_per)
hex70 <- areal_to_hex(b70, c("pct_nonwhite_1970","pct_white_owner_1970","pct_crowded_1970"))

# v1 → v2
m  <- read_csv(file.path(pr, "hex_master_v1.csv"), show_col_types = FALSE)
m2 <- m |>
  left_join(hex40, by = "cell_id") |>
  left_join(hex70, by = "cell_id") |>
  mutate(d_nonwhite_1940_1970 = pct_nonwhite_1970 - pct_nonwhite_1940)

write_csv(m2, file.path(pr, "hex_master_v2.csv"))

cat("Master v2: ", nrow(m2), " cells x ", ncol(m2), " columns\n", sep = "")
cat("\n--- 1940 race composition (% non-white per cell) ---\n")
print(summary(m2$pct_nonwhite_1940))
cat("\n--- 1970 (% non-white per cell) ---\n")
print(summary(m2$pct_nonwhite_1970))
cat("\n--- Change 1940 → 1970 (pp) ---\n")
print(summary(m2$d_nonwhite_1940_1970))
