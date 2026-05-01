svcs <- c("Business_Licensing_and_Grants_WebMercator",
          "Business_Goods_and_Service_WebMercator",
          "Transportation_Rail_Bus_WebMercator",
          "Urban_Tree_Canopy",
          "Environment_Land_WebMercator")
for (s in svcs) {
  cat("\n=== ", s, " ===\n", sep="")
  u <- sprintf("https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/%s/MapServer?f=json", s)
  d <- try(jsonlite::fromJSON(u), silent = TRUE)
  if (inherits(d, "try-error") || is.null(d$layers)) { cat("FAIL\n"); next }
  print(d$layers[, c("id", "name")])
}
