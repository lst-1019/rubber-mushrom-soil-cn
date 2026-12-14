# Evidence-bounded interpretation and reporting

Use this reference when converting vegan outputs into Results, Discussion, or
conclusions. The key rule is:

> Observed pattern, statistical association, ecological inference, and causal
> effect are different evidence levels.

## Required reporting fields

Report:

- R and vegan versions;
- sample and feature counts;
- sample filtering rule and zero handling;
- transformation (`decostand`) and its margin;
- dissimilarity index and binary/quantitative choice;
- distance used by each test;
- model formula and conditioning terms;
- permutation count and restriction strata;
- random seed for random-start procedures;
- adjusted R2 for RDA/db-RDA and variation partitioning;
- scaling when reporting ordination scores;
- exact P values rather than only asterisks;
- packages and code used for figures.

Use `citation("vegan")` to obtain the package citation.

## Alpha diversity

Allowed conclusion:

> "Shannon diversity was higher in treatment A than in treatment B (mean
> difference ..., 95% CI ..., P ...)."

Do not replace the named index with the unqualified phrase "biodiversity" when
only one index was tested. Report richness separately from evenness.

For rarefied richness, state the rarefaction depth and why it is appropriate
for count data. Do not rarefy relative abundances or cover classes and then
describe the result as if it were an individual-based count.

For Rényi diversity, use the profile: one site is unambiguously more diverse
only if its profile is higher across the displayed orders.

## PERMANOVA with `adonis2`

Template when PERMDISP is not significant:

> "Using Bray-Curtis dissimilarities, PERMANOVA provided evidence of
> multivariate community-structure differences among treatments (partial
> R2 = ..., pseudo-F = ..., P = ...). PERMDISP did not detect unequal
> group dispersions (P = ...), so a location-only interpretation is more
> defensible under this model."

Template when PERMDISP is significant:

> "PERMANOVA indicated a distance-matrix difference among treatments
> (partial R2 = ..., pseudo-F = ..., P = ...), but PERMDISP also detected
> heterogeneous within-group dispersion (P = ...). The result therefore
> combines differences in group location and spread and cannot be attributed
> solely to a change in average composition."

Template when PERMANOVA is not significant:

> "Under the chosen transformation, distance, and permutation model, there
> was no evidence of a treatment difference (R2 = ..., pseudo-F = ...,
> P = ...). This is not proof of equivalence, especially with limited
> replication or power."

Use:

- `by = NULL` for the overall model;
- `by = "terms"` for sequential terms in formula order;
- `by = "margin"` for marginal effects.

Do not call sequential and marginal tests interchangeable.

The `adonis2` help page warns that distance-based tests may confound location
and dispersion. The paired interpretation with `betadisper` is required for
strong conclusions.

For one-way tests with explicitly documented design conditions, vegan 2.8-0
also supports `permustat = "modified-F"` and `groups = ...`. This option has
documented restrictions, including no `Condition()` terms, no `by` tests, and
no supported continuous predictors. Check `help("adonis", package = "vegan")`
before using it.

## PERMDISP with `betadisper`

Template:

> "Mean distance to the group spatial median differed among treatments
> (F = ..., permutation P = ...), indicating unequal multivariate
> dispersion."

Do not write that this proves different beta-diversity mechanisms. It measures
distances to group centres under the specified distance.

The current default is the spatial median. The help page warns against the
anti-conservative permutation behaviour of the centroid option for this test.

## NMDS with `metaMDS`

Required description:

> "We ordinated samples with non-metric multidimensional scaling using
> [distance] and k = [2/3], with [number] random starts. Stress was ...;
> convergence/repetition and the Shepard plot were inspected."

Do not write:

- "NMDS axis 1 explained X% of variance";
- "low stress proves treatment effects";
- "stress below a universal threshold is always acceptable."

NMDS is used to describe rank-order structure. Treatment evidence comes from a
test such as `adonis2`, with `betadisper` to assess dispersion.

The vegan FAQ notes that `metaMDS`/`monoMDS` produce Euclidean ordination
configurations, so `envfit` and `ordisurf` are valid. It also states that with
too few points zero stress can accompany non-repeated solutions; use metric
ordination instead when the design is too small.

## Environmental fitting with `envfit`

Allowed statement:

> "The environmental vector for SOC was associated with the ordination
> configuration (r2 = ..., permutation P = ...), pointing toward the direction
> of increasing SOC."

Do not state:

- "SOC drove community composition";
- "the arrow is the causal effect";
- "longer arrows show a larger biological effect."

Arrow lengths are scaled for display and can only be compared within a
consistently scaled plot. `envfit` fits each environmental variable separately
to the chosen ordination axes.

## Constrained ordination with `rda`, `cca`, or `dbrda`

Template:

> "After conditioning on [variables], the constrained model explained an
> adjusted R2 of ... . [Term] had a ... pseudo-F statistic under
> [overall/sequential/marginal] permutation tests (P = ...)."

Requirements:

- justify `rda`, `cca`, or `dbrda` from the chosen geometry and hypotheses;
- avoid fitting every available environmental variable;
- use `alias()` and `vif.cca()` diagnostics;
- report scaling when plotting scores;
- prefer adjusted R2 for an effect-size summary.

The `cca` help page says constrained ordination should reflect clear a priori
hypotheses. If the goal is exploratory, use unconstrained ordination followed
by `envfit`/`ordisurf`, as documented in the introduction.

## Variation partitioning with `varpart`

Template:

> "Using adjusted R2, the unique fraction associated with [X1] was ...,
> the unique fraction associated with [X2] was ..., and their shared fraction
> was ... . Shared variation is not proof that one explanatory table mediates
> the other."

Rules:

- Use adjusted R2 for unbiased comparison.
- Report which fractions are testable in the `varpart` output.
- Negative adjusted R2 and negative non-testable subtraction fractions are
  allowed by the documented method.
- Do not relabel a negative fraction as a negative ecological effect.
- Do not perform arbitrary significance tests on non-testable fractions.

## Taxon contribution with `simper`

Allowed statement:

> "Taxon X contributed ...% of the average Bray-Curtis dissimilarity between
> groups, with permutation P = ... ."

Do not state that taxon X causes the group difference. The `simper` help page
explicitly warns that abundant taxa can contribute strongly even when groups
do not differ, because contribution depends on variation in abundance.

## Microbial-function and causal inference

The vegan workflow describes community composition, diversity, and
environmental association. It does not measure gene expression, enzyme rates,
substrate assimilation, carbon-use efficiency, or causal microbial function.

To conclude that a taxon or community regulates a process, add independent
functional evidence from the project, such as:

- qPCR or metagenomic functional genes;
- enzyme activities or process rates;
- isotope tracing or stable-isotope probing;
- temporal or manipulative experiments;
- culture or synthetic-community validation.

Without such evidence, use "associated with", "co-varied with", or
"consistent with", not "regulated", "caused", or "drove".

## Final Results paragraph pattern

A defensible sequence is:

1. preprocessing and distance;
2. alpha diversity;
3. PERMANOVA effect size and P value;
4. PERMDISP result;
5. ordination as description;
6. environmental or constrained model;
7. taxa-level contributions if needed;
8. limitations and functional validation.

Example:

> "Bray-Curtis distances were calculated after Hellinger transformation.
> PERMANOVA detected compositional differences among treatments
> (partial R2 = 0.18, pseudo-F = ..., P = ...), while PERMDISP did not
> indicate unequal dispersion (P = ...). NMDS showed a stress of ... and
> separated [groups] along the first two axes. The constrained model,
> adjusted for block and depth, had an adjusted R2 of ...; [term] remained
> associated with community structure under [test type] permutations.
> These results establish multivariate association within this experiment,
> but the mechanisms of the associated taxa require independent functional
> evidence."

