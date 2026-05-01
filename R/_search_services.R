d <- jsonlite::fromJSON("https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA?f=json")
nm <- d$services$name
cat(grep("Food|License|Imperv|Heat|Health|Equity|Education|Public_Service", nm,
         value = TRUE, ignore.case = TRUE), sep = "\n")
