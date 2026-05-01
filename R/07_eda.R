suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(janitor)
})

sp <- here("data","spatial"); rw <- here("data","raw")
out_md <- here("output","EDA.md"); dir.create(here("output"), showWarnings = FALSE)

sink(out_md, split = TRUE)

cat("# DC Food Access — EDA\n\n")
cat("_Generated:_ ", as.character(Sys.time()), "\n\n")

profile_df <- function(df, name) {
  cat("## `", name, "`  \n", sep = "")
  cat("**Rows:** ", nrow(df), "  **Cols:** ", ncol(df), "  \n", sep = "")
  if (inherits(df, "sf")) {
    g <- st_geometry_type(df, by_geometry = FALSE)
    cat("**Geometry:** ", as.character(g)[1], "  \n", sep = "")
    df <- st_drop_geometry(df)
  }

  col_tbl <- tibble(
    col = names(df),
    type = map_chr(df, ~ class(.x)[1]),
    n_unique = map_int(df, ~ dplyr::n_distinct(.x)),
    pct_na = round(100 * map_dbl(df, ~ mean(is.na(.x))), 1)
  )
  cat("\n**Columns:**\n\n")
  print(col_tbl, n = Inf)

  num_cols <- names(df)[map_lgl(df, is.numeric)]
  if (length(num_cols)) {
    cat("\n**Numeric summaries:**\n\n")
    num_summary <- map_dfr(num_cols, function(c) {
      v <- df[[c]]
      tibble(col = c,
             min = suppressWarnings(min(v, na.rm = TRUE)),
             med = suppressWarnings(median(v, na.rm = TRUE)),
             mean = suppressWarnings(mean(v, na.rm = TRUE)),
             max = suppressWarnings(max(v, na.rm = TRUE)))
    })
    print(num_summary, n = Inf)
  }

  date_cols <- names(df)[map_lgl(df, ~ inherits(.x, c("Date","POSIXct","POSIXt")))]
  if (length(date_cols)) {
    cat("\n**Date ranges:**\n\n")
    date_summary <- map_dfr(date_cols, function(c) {
      v <- df[[c]]
      tibble(col = c, min = suppressWarnings(min(v, na.rm=TRUE)),
             max = suppressWarnings(max(v, na.rm=TRUE)))
    })
    print(date_summary)
  }

  cat_cols <- names(df)[map_lgl(df, ~ is.character(.x) || is.factor(.x))]
  if (length(cat_cols)) {
    cat("\n**Top categorical values (up to 5 cols, top 6 each):**\n\n")
    pick <- cat_cols[col_tbl$n_unique[match(cat_cols, col_tbl$col)] %in% 2:200]
    pick <- head(pick, 5)
    for (c in pick) {
      cat("\n- `", c, "` —\n", sep = "")
      tt <- df |> count(.data[[c]], sort = TRUE) |> head(6)
      print(tt)
    }
  }
  cat("\n---\n\n")
}

geo_files <- list.files(sp, pattern = "\\.geojson$", full.names = TRUE)
for (f in geo_files) {
  d <- try(read_sf(f), silent = TRUE)
  if (inherits(d, "try-error")) next
  profile_df(d, basename(f))
}

raw_csvs <- list.files(rw, pattern = "\\.csv$", full.names = TRUE)
for (f in raw_csvs) {
  d <- try(read_csv(f, show_col_types = FALSE, progress = FALSE), silent = TRUE)
  if (inherits(d, "try-error")) next
  profile_df(d, basename(f))
}

sink()
message("Wrote ", out_md)
