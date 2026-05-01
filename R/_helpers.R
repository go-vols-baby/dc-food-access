# Shared visual conventions and small utilities used across the analysis
# pipeline. Source this from any script that needs them.

suppressPackageStartupMessages({
  library(ggplot2)
})

# ---- palette ---------------------------------------------------------------
ACCENT  <- "#0d3a66"   # deep navy
WARM    <- "#b94a48"   # muted brick
NEUTRAL <- "grey80"
HIGHLIGHT_LINE <- "grey25"

# ---- canonical academic-leaning theme --------------------------------------
theme_dc <- function(base_size = 11, x_axis = TRUE) {
  thm <- theme_minimal(base_size = base_size, base_family = "sans") +
    theme(
      plot.title          = element_text(face = "bold", size = rel(1.18),
                                         margin = margin(b = 4)),
      plot.subtitle       = element_text(color = "grey35", size = rel(0.95),
                                         margin = margin(b = 12)),
      plot.caption        = element_text(color = "grey45", size = rel(0.78),
                                         hjust = 1, margin = margin(t = 12)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      panel.grid.minor    = element_blank(),
      panel.grid.major.x  = element_blank(),
      panel.grid.major.y  = element_line(color = "grey92", linewidth = 0.35),
      axis.text           = element_text(color = "grey20"),
      axis.title          = element_text(color = "grey25", size = rel(0.92)),
      axis.ticks.length   = unit(3, "pt"),
      legend.position     = "top",
      legend.justification = "left",
      legend.key          = element_blank(),
      legend.title        = element_text(size = rel(0.85), color = "grey25"),
      legend.text         = element_text(size = rel(0.85), color = "grey25"),
      strip.text          = element_text(face = "bold", size = rel(0.92),
                                          hjust = 0, color = "grey15"),
      strip.background    = element_blank(),
      plot.margin         = margin(14, 18, 12, 14)
    )
  if (x_axis) {
    thm <- thm + theme(
      axis.line.x  = element_line(color = "grey25", linewidth = 0.35),
      axis.ticks.x = element_line(color = "grey25", linewidth = 0.35)
    )
  }
  thm
}

# ---- numeric formatting helpers --------------------------------------------
pp_pct <- function(x, digits = 0) {
  paste0(formatC(100 * x, digits = digits, format = "f"), "%")
}

# era markers used across charts
DC_ERAS <- list(
  trump1 = as.Date("2017-01-20"),
  covid  = as.Date("2020-03-15"),
  biden  = as.Date("2021-01-20"),
  trump2 = as.Date("2025-01-20")
)

# annotate vertical era lines on a date-x chart
annotate_eras <- function(p, ymax_frac = 1.05, label_size = 3.0) {
  p +
    geom_vline(xintercept = unname(unlist(DC_ERAS)),
               linetype = "dashed", color = "grey35", linewidth = 0.35) +
    annotate("text",
             x = unname(unlist(DC_ERAS)),
             y = Inf,
             label = c(" Trump I", " COVID", " Biden", " Trump II"),
             hjust = 0, vjust = 1.4, size = label_size, color = "grey30")
}
