# Official source map

All workflow statements in this skill were checked against the official
repository snapshot listed below.

Local snapshot:

`C:\Users\admin\Documents\Codex\2026-12-14\w\work\vegan`

Snapshot package version: 2.8-0.

Upstream `master` commit used for the documentation audit:

`29d863aa0995c0d563dabffd55a72d1dffe5044d`

Commit date: 2026-12-11. The source arrived as the official GitHub archive
because direct `git clone` from this environment could not establish an HTTPS
connection. The archive content, version, and commit identity were checked
against the GitHub repository API.

Remote source:

- Repository: https://github.com/vegandevs/vegan
- Documentation site: https://vegandevs.github.io/vegan/
- Vignettes: https://vegandevs.r-universe.dev/vegan

## Local source files

| Topic | Official file |
|---|---|
| Package scope and installation | `README.md`, `DESCRIPTION`, `vignettes/FAQ-vegan.Rmd` |
| Ordination overview and terminology | `vignettes/intro-vegan.Rnw` |
| Diversity, rarefaction, beta diversity | `vignettes/diversity-vegan.Rnw` |
| Variation-partition diagrams and fraction limits | `vignettes/partitioning.Rnw`, `man/varpart.Rd` |
| Design decisions and RDA scaling | `vignettes/decision-vegan.Rnw` |
| Data standardization | `man/decostand.Rd` |
| Dissimilarities | `man/vegdist.Rd` |
| PERMANOVA | `man/adonis.Rd` |
| PERMDISP | `man/betadisper.Rd`, `man/permutest.betadisper.Rd` |
| NMDS | `man/metaMDS.Rd`, `man/goodness.metaMDS.Rd` |
| Environmental fitting | `man/envfit.Rd` |
| RDA/CCA/db-RDA | `man/cca.Rd` |
| Taxon contribution | `man/simper.Rd` |
| Ordination scores | `man/scores.Rd` |
| Group graphics | `man/ordihull.Rd` |
| Compact tables and heatmaps | `man/vegemite.Rd` |

## Current online help

Use these if the installed package version differs from the snapshot:

- `help(package = "vegan")`
- `browseVignettes("vegan")`
- `help("decostand", package = "vegan")`
- `help("vegdist", package = "vegan")`
- `help("adonis", package = "vegan")`
- `help("betadisper", package = "vegan")`
- `help("metaMDS", package = "vegan")`
- `help("envfit", package = "vegan")`
- `help("cca", package = "vegan")`
- `help("varpart", package = "vegan")`
- `help("simper", package = "vegan")`

## Installation reference

CRAN:

```r
install.packages("vegan")
```

Development source from the official README:

```r
install.packages("remotes")
remotes::install_github("vegandevs/vegan")
```

R-Universe binary repository:

```r
install.packages(
  "vegan",
  repos = c(
    "https://vegandevs.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```
