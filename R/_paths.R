#' Resolve a path inside the project's data tree.
#'
#' Heavy raw files live outside OneDrive (default `C:/dc-data`) so they don't
#' churn cloud sync. Small spatial layers and processed CSVs stay inside the
#' project's `data/` directory under git/OneDrive.
#'
#' Override the local store via `Sys.setenv(DC_DATA_LOCAL = "...")` or by
#' adding `DC_DATA_LOCAL=...` to `~/.Renviron`.
dc_path <- function(...) {
  parts <- c(...)
  local_root <- Sys.getenv("DC_DATA_LOCAL", "C:/dc-data")
  local_try  <- file.path(local_root, paste(parts, collapse = "/"))
  if (file.exists(local_try) || dir.exists(dirname(local_try))) {
    return(local_try)
  }
  here::here("data", paste(parts, collapse = "/"))
}

#' Read a possibly-gzipped sf file. Falls back to plain read_sf.
read_sf_gz <- function(path, ...) {
  if (grepl("\\.gz$", path) && file.exists(path)) {
    sf::read_sf(paste0("/vsigzip/", path), ...)
  } else if (file.exists(paste0(path, ".gz"))) {
    sf::read_sf(paste0("/vsigzip/", path, ".gz"), ...)
  } else {
    sf::read_sf(path, ...)
  }
}
