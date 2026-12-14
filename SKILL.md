---
name: vegan-community-analysis
description: Analyze microbial or other ecological community tables in R with vegan, from input validation and preprocessing through diversity, distance-based tests, ordination, variation partitioning, visualization, and evidence-bounded conclusions. Use for sample-by-feature community data when the work must follow vegan's official vignettes and help pages; exclude FASTQ processing, ASV/OTU calling, and taxonomic annotation, which belong to upstream sequencing tools.
metadata:
  short-description: Reproducible vegan community analysis
---

# vegan community analysis

Use the installed R package `vegan`. Treat its vignettes and help pages as
authoritative. Do not invent functions, arguments, thresholds, or
interpretations.

The development source used to build this skill is the official repository
snapshot at:

`C:\Users\admin\Documents\Codex\2026-12-14\w\work\vegan`

The snapshot identifies `vegan` version 2.8-0. If the installed version differs,
check `packageVersion("vegan")` and consult `help()` for changed arguments.

## Inputs and boundary

Expected inputs:

- A numeric sample-by-feature community matrix, with samples in rows and
  taxa/features in columns.
- A sample metadata table whose sample identifiers exactly match the row names
  of the community matrix.
- Explicit grouping, time, depth, block, or covariate variables needed by the
  study design.

This skill starts from a processed community table. Raw reads, quality control,
ASV/OTU construction, chimera removal, taxonomy assignment, and functional
prediction are upstream operations and are outside vegan's documented scope.

## Required workflow

1. Validate and document the data.

   Run `scripts/validate_community_inputs.R` or perform equivalent checks:
   numeric matrix, unique identifiers, aligned metadata, no missing/non-finite
   values, no empty samples or features, and recorded feature/sample totals.
   Preserve the raw table; create transformed copies.

2. Choose preprocessing from the data type and ecological question.

   Use only documented `decostand()` methods. Explain why the chosen method fits
   the data. For compositional microbiome data, `clr`, `rclr`, `alr`, and the
   corresponding Aitchison distances are documented options; follow the help
   page's rules on zeros and pseudocounts. Do not stack transformations without
   a stated reason.

3. Select and record a dissimilarity.

   Use `vegdist()` and state the index and any binary/zero/transform choices.
   Bray-Curtis is the documented default but is semimetric; Jaccard and
   Aitchison/robust Aitchison are among the documented alternatives. Reuse the
   same justified distance across compatible tests and ordinations unless a
   method-specific reason requires otherwise.

4. Explore alpha and beta diversity.

   Use `specnumber()`, `diversity()`, `renyi()`, `fisher.alpha()`,
   `rarefy()`, `specaccum()`, and `betadiver()` only where their documented
   data requirements are satisfied. Rarefaction and abundance-based richness
   require appropriate count data; do not apply them blindly to relative
   abundances or cover classes.

5. Test group differences and dispersion.

   For multivariate group differences, fit `adonis2()` with an explicit
   formula and permutation design. Report the pseudo-F, partial R2, degrees of
   freedom, and permutation P value. Always run `betadisper()` and
   `permutest()` when a PERMANOVA interpretation could be confounded by unequal
   group dispersion. Use `strata` or the `permute::how()` interface for
   restricted designs when the study has blocks, plots, or repeated measures.

6. Use ordination to describe structure, not as a substitute for a test.

   Use `decorana()`, `metaMDS()`, `pco()`/`wcmdscale()`, `rda()`, `cca()`, or
   `dbrda()` according to the documented geometry and hypothesis. For NMDS,
   inspect the stress, repeated solutions, and `stressplot()`. Do not claim a
   percentage of variance explained by NMDS. For eigenvector methods, use
   `eigenvals()` and `RsquareAdj()` and state the scaling.

7. Relate environmental variables, but label the evidence correctly.

   Use `envfit()` for documented vectors/centroids and `ordisurf()` for smooth
   surfaces. These are ordination fits, not causal models. For constrained
   analysis, prefer an a priori formula interface with `Condition()` for
   partialling and inspect aliased terms, collinearity, and adjusted R2.

8. Partition variation only when explanatory tables are justified.

   Use `varpart()` for two to four explanatory tables under its documented
   assumptions. Interpret adjusted R2, identify which fractions are testable,
   and allow negative estimates to occur. Do not report shared fractions as
   causal mediation.

9. Describe feature contributions cautiously.

   If taxa-level contributions are requested, `simper()` may be used for
   Bray-Curtis contributions with permutation P values. It does not by itself
   establish group-specific effects or biological importance; read the
   `simper` help page warning before interpreting or ordering taxa.

10. Visualize with documented vegan methods.

   Use `plot()` methods, `ordiplot()`, `ordihull()`, `ordiellipse()`,
   `ordispider()`, `orditorp()`, `envfit` plotting, `stressplot()`,
   `plot(varpart())`, `boxplot(betadisper())`, and `vegemite()` as appropriate.
   Use `scores()` for extracting axis coordinates; `scores(..., tidy = TRUE)`
   is documented for data-frame output compatible with `ggvegan`/`ggplot2`.
   Keep axis scaling and transformation in the plot caption.

11. Produce an evidence-bounded report.

   Separate observation, statistical test, ecological inference, and causal
   claim. Report effect sizes, uncertainty/permutation P values, preprocessing,
   version, permutation design, and model formula. Cite R and vegan with
   `citation("vegan")`.

## Resources

- Read `references/workflow-code.md` for an official-example-based workflow and
  runnable code patterns.
- Read `references/interpretation-and-reporting.md` before writing conclusions
  or a Results section.
- Read `references/source-map.md` to trace every behavior to the official
  vignette or help page, and to locate the local source snapshot.
- Run `scripts/check_vegan_environment.R` before analysis.
- Run `scripts/validate_community_inputs.R` for a metadata/matrix audit.
- Run `scripts/smoke_test_vegan.R` after installation to check the documented
  `dune` examples.

## Output expectations

Return:

- a reproducible analysis script or R Markdown/Quarto document;
- a validation and preprocessing record;
- a table of model/test results with effect sizes and P values;
- ordination and diversity figures created with documented vegan methods;
- a concise Results/Interpretation section that distinguishes association from
  causation and states the limitations of the chosen distance, transformation,
  permutation scheme, and model.

