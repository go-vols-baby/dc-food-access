# Pull GWU Center for Washington Area Studies / Leah Brooks's archive of
# decennial Census housing data at the DC block level for 1940, 1950, 1960,
# 1970 — plus the 1940 segregated-schools dataset.
#
# These are the historical-baseline layers. They give us pre-1948 housing
# characteristics at the block scale, which we can later cross with
# 2024 outcomes from the hex master to build persistence designs.

suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(zip)
})
source(here("R","_paths.R"))

raw <- here("data","raw","historical")
sp  <- here("data","spatial","historical")
dir.create(raw, recursive = TRUE, showWarnings = FALSE)
dir.create(sp,  recursive = TRUE, showWarnings = FALSE)

files <- tribble(
  ~name,                          ~url,                                                                                                       ~kind,
  "1940_census_DC.xlsx",          "https://blogs.gwu.edu/centerforwashingtonareastudies/files/2019/11/1940_census_DC.xlsx",                  "csv",
  "1940_census_blocks.zip",       "https://blogs.gwu.edu/centerforwashingtonareastudies/files/2019/11/1940_census_blocks.zip",               "zip",
  "1940_census_DC_Joined.zip",    "https://blogs.gwu.edu/centerforwashingtonareastudies/files/2019/11/1940_census_DC_Joined.zip",            "zip",
  "1950_census_DC.csv",           "http://www.leahbrooks.org/mapping_segregation/1950_census_normalized_2_8_2019.csv",                       "csv",
  "1950_census_blocks.zip",       "http://www.leahbrooks.org/mapping_segregation/Census_Blocks_DC_1950.zip",                                  "zip",
  "1950_census_blocks_joined.zip","http://www.leahbrooks.org/mapping_segregation/1950_census_blocks_joined.zip",                              "zip",
  "1960_census_DC.csv",           "http://www.leahbrooks.org/mapping_segregation/1960_Census_Blocks_normalized_v2.csv",                       "csv",
  "1960_census_blocks.zip",       "http://www.leahbrooks.org/mapping_segregation/Census_Blocks_DC_1960.zip",                                  "zip",
  "1960_census_blocks_joined.zip","http://www.leahbrooks.org/mapping_segregation/1960_census_blocks_joined.zip",                              "zip",
  "1970_census_DC.csv",           "http://www.leahbrooks.org/mapping_segregation/1970_census_normalized.csv",                                 "csv",
  "1970_census_blocks.zip",       "http://www.leahbrooks.org/mapping_segregation/Census_Blocks_DC_1970.zip",                                  "zip",
  "1970_census_blocks_joined.zip","http://www.leahbrooks.org/mapping_segregation/1970_census_blocks_joined.zip",                              "zip",
  "segregated_schools.xlsx",      "https://blogs.gwu.edu/centerforwashingtonareastudies/files/2019/11/segregated_schools_arc_export_10_31_2019.xlsx", "csv"
)

# download
for (i in seq_len(nrow(files))) {
  out <- file.path(raw, files$name[i])
  if (!file.exists(out)) {
    message("Downloading ", files$name[i], "...")
    tryCatch(download.file(files$url[i], out, mode = "wb", quiet = TRUE),
             error = function(e) message("  FAIL: ", e$message))
  } else {
    message("Already on disk: ", files$name[i])
  }
}

# unzip the *_joined zips into spatial/historical/
joined_zips <- files |> filter(grepl("_joined\\.zip$|_blocks\\.zip$", name))
for (i in seq_len(nrow(joined_zips))) {
  src <- file.path(raw, joined_zips$name[i])
  if (file.exists(src)) {
    out_dir <- file.path(sp, sub("\\.zip$", "", joined_zips$name[i]))
    dir.create(out_dir, showWarnings = FALSE)
    tryCatch(zip::unzip(src, exdir = out_dir),
             error = function(e) message("  unzip fail ", joined_zips$name[i], ": ", e$message))
  }
}

# inventory what we have
cat("\n=== Historical files on disk ===\n")
print(tibble(file = list.files(raw, recursive = TRUE),
             size_kb = round(file.info(file.path(raw, list.files(raw, recursive = TRUE)))$size / 1024, 1)))

cat("\n=== Spatial extracts ===\n")
print(tibble(file = list.files(sp, recursive = TRUE)))
