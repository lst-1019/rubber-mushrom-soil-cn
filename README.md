# vegan-community-analysis

A Codex skill for reproducible microbial and ecological community analysis
with the R package `vegan`.

The skill follows the official `vegan` vignettes and help pages and covers:

- community-table and metadata validation;
- `decostand()` preprocessing and `vegdist()` selection;
- alpha/beta diversity, rarefaction, and accumulation curves;
- PERMANOVA with `adonis2()` and dispersion checks with `betadisper()`;
- DCA, NMDS, RDA, CCA, db-RDA, `envfit()`, and `ordisurf()`;
- constrained permutation tests and adjusted R-squared;
- `varpart()` variation partitioning;
- `simper()` contributions;
- documented vegan visualizations;
- evidence-bounded interpretation and reporting.

## Install as a personal Codex skill

On macOS or Linux:

```sh
git clone https://github.com/OWNER/vegan-community-analysis.git \
  "$HOME/.codex/skills/vegan-community-analysis"
```

On Windows PowerShell:

```powershell
git clone https://github.com/OWNER/vegan-community-analysis.git `
  "$env:USERPROFILE\.codex\skills\vegan-community-analysis"
```

Replace `OWNER` with the GitHub account that hosts this repository.

## Invoke

```text
$vegan-community-analysis analyze my community table
```

## Scope

This skill begins with a processed sample-by-feature community table. FASTQ
processing, ASV/OTU calling, and taxonomy assignment belong to upstream
sequencing tools.

The documentation audit used `vegan` 2.8-0. Check the installed package version
before using version-specific arguments.

