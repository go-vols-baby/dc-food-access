suppressPackageStartupMessages({
  library(tidyverse); library(jsonlite); library(here)
})

raw_dir <- here("data","raw"); dir.create(raw_dir, recursive=TRUE, showWarnings=FALSE)
out <- file.path(raw_dir, "bbl.csv")
if (file.exists(out)) {
  message("skip (exists): ", out); quit(save="no")
}

base <- "https://maps2.dcgis.dc.gov/dcgis/rest/services/FEEDS/DCRA/FeatureServer/0"
total <- fromJSON(paste0(base, "/query?where=1%3D1&returnCountOnly=true&f=json"))$count
message("BBL records: ", total)

page <- 2000
offsets <- seq(0, total - 1, by = page)

pull_page <- function(off) {
  q <- sprintf("%s/query?where=1%%3D1&outFields=*&f=json&resultOffset=%d&resultRecordCount=%d",
               base, off, page)
  tf <- tempfile(fileext = ".json")
  download.file(q, tf, mode = "wb", quiet = TRUE)
  d <- fromJSON(tf, flatten = TRUE)
  unlink(tf)
  if (is.null(d$features) || length(d$features) == 0) return(NULL)
  as_tibble(d$features)
}

raw <- map_dfr(offsets, pull_page, .progress = TRUE)
names(raw) <- sub("^attributes\\.", "", names(raw))

date_cols <- grep("DATE", names(raw), value = TRUE)
raw <- raw |>
  mutate(across(all_of(date_cols),
                ~ as.POSIXct(.x / 1000, origin = "1970-01-01", tz = "UTC"))) |>
  mutate(across(all_of(date_cols), as.Date))

write_csv(raw, out)
message("BBL pull complete. Rows: ", nrow(raw),
        ". Issue date range: ",
        min(raw$LICENSE_ISSUE_DATE, na.rm=TRUE), " to ",
        max(raw$LICENSE_ISSUE_DATE, na.rm=TRUE))
