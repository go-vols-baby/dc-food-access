d <- jsonlite::fromJSON("https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA?f=json")
cat(grep("License|DCRA|Business", d$services$name,
         value = TRUE, ignore.case = TRUE), sep = "\n")
cat("\n--- FEEDS folder ---\n")
d2 <- jsonlite::fromJSON("https://maps2.dcgis.dc.gov/dcgis/rest/services/FEEDS?f=json")
cat(d2$services$name, sep = "\n")
