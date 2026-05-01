d <- sf::read_sf(here::here("data","spatial","neighborhood_clusters.geojson"))
cat(grep("Columb|Mount|Pleasant|Adams|Howard|Kalor", d$NBH_NAMES,
         value = TRUE, ignore.case = TRUE), sep = "\n")
