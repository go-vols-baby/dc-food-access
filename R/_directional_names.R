# Directional / locational labels for each cluster system.
# Derived by inspecting where each cluster concentrates geographically.
# Used by the new LaTeX-style cluster packets.

DIRECTIONAL_NAMES <- list(

  C1_k5 = c(
    "1" = "Upper Northwest",     # high elevation ridge
    "2" = "Riverbottom",         # Anacostia floodplain, low elevation
    "3" = "Downtown Core",       # impervious, hot, low canopy
    "4" = "Rock Creek Corridor", # forested slopes
    "5" = "Mid-City"             # transitional
  ),

  C2_k5 = c(
    "1" = "Central Spine",       # downtown / metro corridor
    "2" = "Inner Northwest",     # grocery-rich, lower metro
    "3" = "Far East",            # underserved, far from everything
    "4" = "Mid Ring",            # transitional access
    "5" = "Outer NW + East"      # bus-served, no metro
  ),

  C3_k5 = c(
    "1" = "Northeast",           # majority-Black middle-income
    "2" = "North Central",       # Latino-Black mixed mid-income
    "3" = "Inner West",          # white upper-middle
    "4" = "Upper Northwest",     # white wealthy
    "5" = "East of the River"    # majority-Black low-income
  ),

  C4 = c(
    "0" = "Mixed City",
    "1" = "Federal Mall & Riverfront",
    "2" = "Residential Neighborhoods"
  ),

  C6_k5 = c(
    "1" = "Upper NW Forested",
    "2" = "Inner Northwest",
    "3" = "East of the River",
    "4" = "Downtown / Inner",
    "5" = "Federal Core"
  )
)

apply_directional_name <- function(x, system) {
  lookup <- DIRECTIONAL_NAMES[[system]]
  if (is.null(lookup)) return(x)
  out <- unname(lookup[as.character(x)])
  factor(out, levels = unname(lookup))
}
