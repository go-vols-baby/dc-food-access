# Research plan

## North star

**"Imprinted on the asphalt: how 1937 redlining boundaries still predict
surface temperature, greenspace loss, and food access in 21st-century DC."**

Method: spatial regression discontinuity at 1937 HOLC grade boundaries.
Outcome of interest: surface temperature (primary), NDVI persistence,
food-store density (secondary).

## Side case study

**"The 9-to-5 collapse and the long boom: DC commercial life across COVID,
Trump I, Biden, and Trump II (2017–2026)."**

Method: descriptive + simple event study. Outcomes: liquor licence
cancellation rate, BBL category mix (caveat-flagged), 311 rodent reports,
ACS federal-employment estimates per tract.

This is intentionally less rigorous than the north star — its job is to
*ground* the main study in a recent, vivid story without overclaiming
identification.

## Cluster analyses to run (each gets a preliminary-results checkpoint)

| # | Name | Inputs | Method |
|---|---|---|---|
| C1 | Physical microclimates | elevation, slope, NDVI, LST, impervious, canopy | k-means, k = 5–8 |
| C2 | Built-environment / accessibility | distances to grocery, metro, park, schools, federal | k-means on standardised distances |
| C3 | Demographic types | income, race, age, education, vehicle access, SNAP | k-means, hierarchical |
| C4 | Combined typology | first 3 PCs of all features | HDBSCAN |
| C5 | Spatially constrained | all features, contiguity required | SKATER |
| C6 | Hierarchical with dendrogram | all standardised features | Ward linkage, multi-k cuts |

For each: produce one PNG of the typology map + a small table of cluster
centroids + a one-paragraph "what this cluster looks like" interpretation,
*before* writing it up or moving on.

## Pipeline (this is the order)

1. **Build 100 m hex grid + join all existing layers** → `R/20_hex_grid.R`
2. **Pull elevation (DEM, no auth)** via `elevatr` → `R/21_pull_elevation.R`
3. **Pull HOLC polygons (no auth)** from U. Richmond Mapping Inequality → `R/22_pull_holc.R`
4. **Pull WMATA historical ridership** → `R/23_pull_wmata.R`
5. **Pull Sentinel-2 NDVI summer composite** via Microsoft Planetary Computer → `R/24_pull_ndvi.R`
6. **Pull Landsat thermal LST** → `R/25_pull_lst.R`
7. **Build cell-level master table** with all features + dummies + distances → `R/30_master_table.R`
8. **Cluster analyses C1–C6** with checkpoints → `R/31_clusters.R` ... `R/36_clusters.R`
9. **HOLC RD analysis** → `R/40_holc_rd.R`
10. **Eras case study** → `R/50_eras_case_study.R`
11. **Quarto draft of blog post** → `posts/dc/index.qmd`

## Checkpoint protocol

After each cluster analysis (and after each major data pull), I produce:
- One headline visual
- A short numerical summary
- A "what to do next" question

You approve, redirect, or veto. We don't move on without that.

## Session structure

We can stay in one session for the build phase. When we hit:
- A *long-running* data pull (Sentinel-2 mosaic build, Landsat scene
  assembly): kick it off as a background subprocess, not a separate
  session.
- A *literature review* sprint (reading and notes): worth its own focused
  session because the mental mode is different.
- The *Quarto write-up*: definitely its own session — writing is its own
  discipline.

For now: one session, building.
