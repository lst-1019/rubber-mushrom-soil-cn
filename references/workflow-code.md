# Official-example-based workflow

This reference adapts examples from the bundled `vegan` 2.8-0 source and
vignettes. Replace object names with project names, but keep the documented
function interfaces and evidence limits.

## 1. Load and audit the community table

Community matrices used with ordination must be numeric and have samples in
rows. The FAQ specifically warns that character columns or row names read as
data cause failures.

```r
library(vegan)

comm <- as.matrix(read.csv(
  "community.csv",
  row.names = 1,
  check.names = FALSE
))
meta <- read.csv("metadata.csv", check.names = FALSE)

storage.mode(comm) <- "numeric"
stopifnot(
  identical(rownames(comm), as.character(meta$sample_id)),
  !anyNA(comm),
  all(is.finite(comm))
)
```

Run `scripts/validate_community_inputs.R` for the full audit.

## 2. Preprocess explicitly with `decostand()`

Do not hide a double transformation. Record the exact method.

```r
# Example documented for community data: Hellinger scaling
comm_hel <- decostand(comm, method = "hellinger")

# Examples documented for compositional data
comm_clr <- decostand(
  comm,
  method = "clr",
  pseudocount = 1
)

comm_rclr <- decostand(
  comm,
  method = "rclr",
  impute = TRUE
)
```

The `decostand` help page documents these methods and their zero-handling
assumptions. `clr` requires positive values and a pseudocount; `rclr` is the
documented zero-tolerant alternative.

## 3. Choose a dissimilarity with `vegdist()`

```r
dis_bray <- vegdist(comm, method = "bray")
dis_jaccard <- vegdist(comm, method = "jaccard")
dis_ait <- vegdist(comm, method = "robust.aitchison")
```

Record:

- whether data are quantitative or presence/absence;
- whether a transformation preceded the distance;
- the index and its properties;
- why that index answers the ecological question.

`vegdist` documents Bray-Curtis as semimetric and Jaccard as metric, and
provides Aitchison and robust Aitchison distances for compositional data.

## 4. Explore alpha diversity and sample completeness

Some diversity functions require count data. Check this before use.

```r
richness <- specnumber(comm)
shannon <- diversity(comm, index = "shannon")
simpson <- diversity(comm, index = "simpson")

# Documented Pielou evenness formula
evenness <- shannon / log(richness)

# Diversity profile
renyi_profile <- renyi(comm)
plot(renyi_profile)

# Species accumulation: documented recommended exact method
sac <- specaccum(comm)
plot(sac, ci.type = "polygon", ci.col = "lightblue")
```

Only use rarefaction when the values are valid count data and the question
requires standardization by number of individuals:

```r
rarefied_richness <- rarefy(comm, sample = min(rowSums(comm)))
```

The vegan diversity vignette warns that rarefaction curves can cross and rank
orders can change with rarefaction depth.

## 5. Explore beta diversity

```r
beta <- vegdist(comm, binary = TRUE)
mean_beta <- mean(beta)

# List the beta-diversity indices supported by betadiver
betadiver(help = TRUE)

# Use an explicitly justified method, for example the documented "z" example
z_beta <- betadiver(comm, method = "z")
```

Do not choose a beta-diversity index solely because it is familiar. State what
the index measures.

## 6. PERMANOVA and PERMDISP

`adonis2` partitions a distance matrix with linear predictors. Use the same
justified distance for the compatible tests.

```r
set.seed(2026)

permanova <- adonis2(
  dis_bray ~ treatment + pH,
  data = meta,
  permutations = 999,
  by = "terms"
)
permanova
```

For a blocked or nested design, restrict permutations using a documented
strata design:

```r
permanova_blocked <- adonis2(
  dis_bray ~ treatment,
  data = meta,
  permutations = 999,
  strata = block,
  by = "terms"
)
```

PERMANOVA can confound group location and within-group dispersion. The vegan
help page directs users to the sister function `betadisper`.

```r
dispersion <- betadisper(dis_bray, group = meta$treatment)
dispersion

permutest(
  dispersion,
  pairwise = TRUE,
  permutations = 999
)

plot(dispersion)
boxplot(dispersion)
```

Default `betadisper` now uses a spatial median because the help page warns that
the permutation test with `type = "centroid"` can be anti-conservative.

## 7. Unconstrained ordination

### DCA

```r
dca <- decorana(comm)
plot(dca, type = "n")
points(dca, display = "sites", pch = 21, bg = "grey80")
text(dca, display = "species", cex = 0.7, col = "darkred")
```

### NMDS

`metaMDS` performs repeated random starts, Procrustes comparison, scaling, and
species-score addition. If preprocessing is explicit, disable automatic
transformation.

```r
set.seed(2026)
nmds <- metaMDS(
  comm,
  distance = "bray",
  k = 2,
  try = 20,
  trymax = 100,
  autotransform = FALSE,
  trace = FALSE
)

nmds$stress
stressplot(nmds)
```

Do not report a proportion of variance explained by NMDS. Evaluate stress,
convergence/repeated solutions, and the Shepard plot.

```r
plot(nmds, type = "n")
points(
  nmds,
  display = "sites",
  pch = 21,
  bg = as.numeric(factor(meta$treatment))
)
ordihull(
  nmds,
  groups = meta$treatment,
  label = TRUE
)
```

## 8. Environmental vectors and surfaces

```r
env <- envfit(
  nmds ~ pH + SOC + TN,
  data = meta,
  permutations = 999
)
env

plot(nmds, type = "p")
plot(env, p.max = 0.05)
```

`envfit` fits vectors or factor centroids to ordination scores. It does not
establish causal effects. The vegan FAQ confirms that its NMDS configuration
is metric Euclidean space, so `envfit` and `ordisurf` are valid after `metaMDS`
and `monoMDS`.

```r
ordisurf(
  nmds ~ SOC,
  data = meta,
  add = TRUE
)
```

## 9. Constrained ordination

Use an a priori model. The introduction warns against fitting all available
environmental variables.

```r
rda_model <- rda(
  comm_hel ~ treatment + pH + Condition(depth),
  data = meta
)

anova(rda_model, by = "term", permutations = 999)
RsquareAdj(rda_model)
vif.cca(rda_model)
alias(rda_model)
```

For a chi-square geometry and a justified hypothesis:

```r
cca_model <- cca(
  comm ~ treatment + pH + Condition(depth),
  data = meta
)
anova(cca_model, by = "term", permutations = 999)
```

For arbitrary dissimilarities:

```r
dbrda_model <- dbrda(
  dis_bray ~ treatment + pH,
  data = meta
)
anova(dbrda_model, by = "term", permutations = 999)
```

Report the model formula, conditioning terms, scaling, permutation design, and
adjusted R2. Check aliasing and collinearity before interpreting terms.

## 10. Variation partitioning

`varpart` partitions variation among two to four explanatory tables with
adjusted R2. It allows collinear variables within an explanatory table and
identifies which fractions are testable.

```r
vp <- varpart(
  comm,
  ~ pH + SOC,
  ~ TN,
  ~ treatment,
  data = meta,
  transfo = "hellinger"
)

vp
summary(vp)
plot(vp)
```

The help page explicitly notes that adjusted R2 and particularly non-testable
subtraction fractions can be negative. Report them as estimates, not as
negative biological effects.

## 11. Taxon contributions

```r
sim <- simper(
  comm,
  group = meta$treatment,
  permutations = 999
)

summary(sim, ordered = TRUE)
```

The `simper` help page warns that the most abundant taxa can rank highly even
when groups do not differ. Use its permutation results and do not call a
contribution a causal effect.

## 12. Publication graphics

Build an empty plot and add documented layers:

```r
plot(nmds, type = "n")
points(
  nmds,
  display = "sites",
  pch = 21,
  bg = as.numeric(factor(meta$treatment)),
  cex = 1.1
)
ordiellipse(
  nmds,
  groups = meta$treatment,
  kind = "ehull",
  label = TRUE
)
```

For constrained ordination:

```r
plot(
  rda_model,
  type = "n"
)
points(rda_model, display = "sites", pch = 21)
text(rda_model, display = "species", cex = 0.7)
```

Compact community-table display:

```r
vegemite(comm, use = meta$treatment, scale = "log")
tabasco(comm, use = meta$treatment, scale = "column")
```

`tabasco(..., scale = "column")` follows the help page's documented row/column
scaling options.

Extract axis scores rather than indexing internal model components:

```r
site_scores <- scores(nmds, display = "sites", choices = 1:2)
species_scores <- scores(nmds, display = "species", choices = 1:2)

# Documented data-frame output for ggvegan/ggplot2
site_tidy <- scores(
  nmds,
  display = "sites",
  tidy = TRUE
)
str(site_tidy)
```

Use `scores()` for scaling and transformation. The help page advises against
directly accessing raw internal ordination scores.

## 13. Minimal official smoke test

Run:

```sh
Rscript scripts/smoke_test_vegan.R
```

The script uses only the documented `dune` and `dune.env` examples and checks
`metaMDS`, `envfit`, `betadisper`, `adonis2`, and `varpart`.
