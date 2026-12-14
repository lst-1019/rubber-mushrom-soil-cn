#!/usr/bin/env Rscript

suppressPackageStartupMessages(library(vegan))

if (utils::compareVersion(
  as.character(utils::packageVersion("vegan")),
  "2.8-0"
) < 0L) {
  warning(
    "Smoke test created with vegan 2.8-0; checking the installed version.",
    call. = FALSE
  )
}

data(dune)
data(dune.env)

set.seed(2026)

nmds <- metaMDS(
  dune,
  trymax = 50,
  trace = FALSE
)

env <- envfit(
  nmds ~ A1 + Management,
  data = dune.env,
  permutations = 99
)

dispersion <- betadisper(
  vegdist(dune),
  dune.env$Management
)

dispersion_test <- permutest(
  dispersion,
  permutations = 99,
  pairwise = TRUE
)

permanova <- adonis2(
  dune ~ Management + A1,
  data = dune.env,
  permutations = 99,
  by = "terms"
)

variation <- varpart(
  dune,
  ~ A1,
  ~ Management,
  data = dune.env,
  transfo = "hellinger"
)

stopifnot(
  inherits(nmds, "metaMDS"),
  is.finite(nmds$stress),
  inherits(env, "envfit"),
  inherits(dispersion, "betadisper"),
  inherits(dispersion_test, "permutest.betadisper"),
  inherits(permanova, "anova.cca"),
  inherits(variation, "varpart")
)

cat("vegan:", as.character(packageVersion("vegan")), "\n")
cat("NMDS stress:", nmds$stress, "\n")
cat("\nPERMANOVA:\n")
print(permanova)
cat("\nPERMDISP:\n")
print(dispersion_test)
cat("\nVariation partitioning:\n")
print(variation)
cat("\nSmoke test: PASS\n")

