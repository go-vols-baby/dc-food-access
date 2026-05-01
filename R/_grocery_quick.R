suppressPackageStartupMessages({
  library(tidyverse); library(sf); library(here); library(ggplot2)
})

u <- "https://maps2.dcgis.dc.gov/dcgis/rest/services/DCGIS_DATA/Business_Goods_and_Service_WebMercator/MapServer/4/query?where=1%3D1&outFields=*&outSR=4326&f=geojson&resultRecordCount=2000"
tf <- tempfile(fileext = ".geojson")
download.file(u, tf, mode = "wb", quiet = TRUE)
g <- st_read(tf, quiet = TRUE)
unlink(tf)

dir.create(here("data","spatial"), recursive = TRUE, showWarnings = FALSE)
st_write(g, here("data","spatial","grocery_stores.geojson"),
         delete_dsn = TRUE, quiet = TRUE)

present_cols <- grep("^PRESENT", names(g), value = TRUE)
year_of <- function(x) {
  n <- as.integer(sub("PRESENT","", x))
  ifelse(n < 50, 2000 + n, 1900 + n)
}
years <- year_of(present_cols)

g_df <- g |> st_drop_geometry()

first_year <- map_int(seq_len(nrow(g_df)), function(i) {
  flags <- as.character(unlist(g_df[i, present_cols]))
  hits <- which(tolower(flags) %in% c("yes","y","1","true"))
  if (!length(hits)) NA_integer_ else min(years[hits])
})

g_open <- g_df |> mutate(first_present_year = first_year)

cat("\n--- SAMPLE: 8 grocery stores with first-present year ---\n")
sample_cols <- intersect(c("STORENAME","ADDRESS","WARD","ZIPCODE","first_present_year"), names(g_open))
print(g_open |> select(all_of(sample_cols)) |>
        slice_sample(n = 8) |> as_tibble())

cat("\n--- FIRST-PRESENT YEAR distribution ---\n")
print(g_open |> count(first_present_year) |> arrange(first_present_year))

p <- ggplot(g_open |> filter(!is.na(first_present_year)),
            aes(x = factor(first_present_year))) +
  geom_bar(fill = "#2ca02c") +
  geom_text(stat = "count", aes(label = after_stat(count)),
            vjust = -0.4, size = 3.2, color = "grey25") +
  labs(
    title = "DC grocery stores by year first observed in city dataset",
    subtitle = paste0("n = ", sum(!is.na(g_open$first_present_year)),
                      " stores with at least one PRESENT_yy = Yes flag"),
    x = "First year flagged 'present' in DC Open Data",
    y = "Number of grocery stores",
    caption = "Source: DC Open Data — Grocery Store Locations"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.x = element_blank(),
        plot.title.position = "plot")

dir.create(here("output"), showWarnings = FALSE)
ggsave(here("output", "grocery_first_year.png"),
       p, width = 9, height = 5, dpi = 150, bg = "white")
cat("\nWrote output/grocery_first_year.png\n")
