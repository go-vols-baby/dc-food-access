pkgs <- c("tidyverse","sf","tidycensus","tigris","leaflet",
          "jsonlite","httr2","mapview","osmdata","here","janitor")
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing)) install.packages(missing, repos = "https://cloud.r-project.org")
invisible(lapply(pkgs, library, character.only = TRUE))
options(tigris_use_cache = TRUE)
