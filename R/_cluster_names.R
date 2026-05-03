# Human-readable labels for each cluster system.
# Names are derived from the centroid summaries; see literature/research_plan.md
# for a written justification when we publish.
# Order of names in each vector matches the underlying numeric cluster id
# (e.g. C1[1] is the label for k-means cluster id "1").

CLUSTER_NAMES <- list(

  # C1 - physical microclimates (k = 5)
  C1_k5 = c(
    "1" = "Upper NW Ridge",        # elev 85 m, canopy 49%, impv 34%
    "2" = "River Floodplain",      # elev 6 m, low canopy, low impv
    "3" = "Downtown Heat Island",  # impv 58%, airtemp 35.4 C, lowest canopy
    "4" = "Forested Slopes",       # canopy 66%, slope 8.7 deg, coolest
    "5" = "Transitional Mid"       # mid-mid-mid
  ),

  # C2 - built environment / accessibility (k = 5)
  C2_k5 = c(
    "1" = "Dense Urban Core",      # d_grocery 521 m, d_metro 318 m
    "2" = "Grocery-Rich Inner",    # d_grocery 292 m, d_metro 653 m
    "3" = "Underserved Far",       # d_grocery > 1.7 km, d_metro > 1.7 km
    "4" = "Mid Access Ring",       # d_grocery 887 m, d_metro 615 m
    "5" = "Bus-Only Outer"         # d_metro 1694 m, d_bus 150 m
  ),

  # C3 - demographic typology (k = 5)
  C3_k5 = c(
    "1" = "Middle-Income Black",   # $103 k, 12% poverty, 69% Black
    "2" = "Mixed Latino-Black",    # $106 k, 14% poverty, 26% Hispanic
    "3" = "Upper-Middle White",    # $148 k,  9% poverty, 17% Black
    "4" = "Wealthy White",         # $195 k,  4% poverty, 17% Black
    "5" = "Low-Income Black"       # $61 k, 28% poverty, 82% Black
  ),

  # C4 - PCA + HDBSCAN
  C4 = c(
    "0" = "Mixed (noise)",         # 1616 cells outside dense regions
    "1" = "Federal Mall & Rivers", # elev 2 m, low canopy, low impv, low density
    "2" = "Mainstream Residential" # the bulk: elev 47 m, mid everything
  ),

  # C6 - hierarchical Ward (k = 5)
  C6_k5 = c(
    "1" = "Wealthy NW Forested",   # $199 k, canopy 65%, 27% Black
    "2" = "Upper-NW Residential",  # $169 k, canopy 47%, 12% Black
    "3" = "East-of-River Black",   # $72 k, 23% poverty, 79% Black, low canopy
    "4" = "Downtown Mixed",        # impv 56%, airtemp 35 C, 13% poverty
    "5" = "Federal Core"           # elev 2 m, low everything, near Mall
  )
)

apply_cluster_names <- function(x, system) {
  lookup <- CLUSTER_NAMES[[system]]
  if (is.null(lookup)) return(x)
  out <- unname(lookup[as.character(x)])
  factor(out, levels = unname(lookup))
}
