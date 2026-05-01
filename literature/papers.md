# Literature for the DC project

A running annotated bibliography. Adding as we go.
**Cite confidence**: ★ verified by direct fetch · ✓ I'm confident from training · ? to be verified.

## Anchor papers (north star)

### 1. Aaronson, Hartley, Mazumder (2021) — HOLC redlining

**Confidence**: ?
**Citation (tentative)**: Aaronson, D., Hartley, D., Mazumder, B. (2021). "The Effects of the 1930s HOLC 'Redlining' Maps." *American Economic Journal: Economic Policy* 13 (4): 355–392.

**What they do**: Boundary regression discontinuity at HOLC C/D borders. Show
persistent effects on home ownership, house values, credit access into the
2010s — 80 years after the maps were drawn.

**Why it matters here**: This is our methodological template. We'd run the
same RD design but on a different outcome — surface temperature, NDVI,
food-store density — instead of credit.

**Verify**: pull the paper PDF (Federal Reserve Bank of Chicago WP version
exists open access).

### 2. Heblich, Redding, Sturm (2020) — London metropolis

**Confidence**: ?
**Citation (tentative)**: Heblich, S., Redding, S., Sturm, D. (2020). "The Making of the Modern Metropolis: Evidence from London." *Quarterly Journal of Economics* 135 (4): 2059–2133.

**What they do**: Use the historical introduction of the London Underground
to identify the causal effect of commuting access on land use, density, and
house prices. Granular geography.

**Why it matters here**: The cleanest blueprint for our metro-ridership /
greenspace-shift sub-analysis. They use historical infrastructure rollout as
an exogenous shock.

**Verify**: open access version on Stephen Redding's Princeton page.

### 3. Chetty, Hendren et al. (2018) — Opportunity Atlas

**Confidence**: ?
**Citation (tentative)**: Chetty, R., Friedman, J., Hendren, N., Jones, M., Porter, S. (2018). "The Opportunity Atlas: Mapping the Childhood Roots of Social Mobility." NBER Working Paper 25147 (and related JEP / QJE papers).

**What they do**: Tract-level estimates of intergenerational mobility for
the entire US, using IRS data. Demonstrates that *neighborhood* matters
beyond family characteristics.

**Why it matters here**: Establishes the legitimacy of tract-level outcome
analysis with rigorous controls. Their "place effects" framing is what we
adapt.

**Verify**: opportunityatlas.org has the public-facing version; NBER WP free.

## Secondary candidates (to triage when we're ready)

| Paper (tentative cite) | Topic | Confidence |
|---|---|---|
| Ahlfeldt, Redding, Sturm, Wolf (2015) — "Economics of Density" *Econometrica* | Berlin Wall NQE, urban model | ✓ |
| Chyn (2018) — "Moved to Opportunity" *AER* | Public housing demolition long-run | ✓ |
| Couture, Gaubert, Handbury, Hurst (2024) — "Income Growth and Distributional Effects of Urban Spatial Sorting" *RES* | Gentrification mechanics | ✓ |
| Hornbeck (2012) — "Enduring Impact of the American Dust Bowl" *AER* | Geographic shocks → persistence | ✓ |
| Hsu, Sheriff, Chakraborty, Manya (2021) — *Nature Comms* | Urban heat × race, US cities | ✓ |
| Wolch, Byrne, Newell (2014) — *Landscape & Urban Planning* | Green gentrification framework | ✓ |
| Banzhaf, Ma, Timmins (2019) — *AR Resources* | Causal claims on environmental disparities | ✓ |
| Boustan, Kahn, Rhode (2012) — "Moving to Higher Ground" *AER P&P* | Climate shocks → migration | ✓ |

## Workflow for citing

1. When a paper becomes load-bearing for a result we publish, **fetch the PDF/abstract** via the journal page and update its entry to ★.
2. Quote no more than 15 words from any source. Paraphrase findings.
3. Maintain a `references.bib` only when we're drafting the post — not now.
