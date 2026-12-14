options(width = 120)

args <- commandArgs(trailingOnly = TRUE)
output_dir <- if (length(args) >= 1L) {
  args[[1L]]
} else {
  "outputs/vegan-official-reproduction"
}

figure_dir <- file.path(output_dir, "figures")
data_dir <- file.path(output_dir, "data")

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(data_dir, recursive = TRUE, showWarnings = FALSE)

suppressPackageStartupMessages(library(vegan))

writeLines(
  capture.output(sessionInfo()),
  file.path(output_dir, "session-info.txt")
)

data(dune)
data(dune.env)
data(BCI)
data(BCI.env)
data(varespec)
data(varechem)
data(mite)
data(mite.env)
data(mite.pcnm)

write.csv(
  data.frame(sample_id = rownames(dune), dune, check.names = FALSE),
  file.path(data_dir, "dune.csv"),
  row.names = FALSE
)
write.csv(
  data.frame(sample_id = rownames(dune.env), dune.env, check.names = FALSE),
  file.path(data_dir, "dune-env.csv"),
  row.names = FALSE
)
write.csv(
  data.frame(sample_id = rownames(BCI), BCI, check.names = FALSE),
  file.path(data_dir, "bci.csv"),
  row.names = FALSE
)

dataset_audit <- data.frame(
  dataset = c("dune", "BCI", "varespec", "mite"),
  samples = c(nrow(dune), nrow(BCI), nrow(varespec), nrow(mite)),
  features = c(ncol(dune), ncol(BCI), ncol(varespec), ncol(mite)),
  minimum = c(min(dune), min(BCI), min(varespec), min(mite)),
  maximum = c(max(dune), max(BCI), max(varespec), max(mite)),
  zero_proportion = c(
    mean(dune == 0),
    mean(BCI == 0),
    mean(varespec == 0),
    mean(mite == 0)
  ),
  empty_samples = c(
    sum(rowSums(dune) == 0),
    sum(rowSums(BCI) == 0),
    sum(rowSums(varespec) == 0),
    sum(rowSums(mite) == 0)
  ),
  empty_features = c(
    sum(colSums(dune) == 0),
    sum(colSums(BCI) == 0),
    sum(colSums(varespec) == 0),
    sum(colSums(mite) == 0)
  )
)
write.csv(
  dataset_audit,
  file.path(output_dir, "dataset-audit.csv"),
  row.names = FALSE
)

## Preprocessing and distance choices -------------------------------------

dune_hellinger <- decostand(dune, method = "hellinger")
dune_wisconsin <- wisconsin(dune)
dune_pa <- decostand(dune, method = "pa")
dune_rclr <- decostand(dune, method = "rclr", impute = TRUE)
dune_clr <- decostand(
  dune,
  method = "clr",
  pseudocount = 1
)

dis_bray <- vegdist(dune, method = "bray")
dis_jaccard <- vegdist(dune, method = "jaccard")
dis_robust_aitchison <- vegdist(dune, method = "robust.aitchison")

preprocessing_audit <- data.frame(
  check = c(
    "hellinger_row_squared_sum_max_error",
    "hellinger_negative_values",
    "wisconsin_minimum",
    "presence_absence_unique_values",
    "rclr_finite_after_imputation",
    "clr_finite_after_pseudocount",
    "bray_range",
    "jaccard_range",
    "robust_aitchison_finite"
  ),
  value = c(
    max(abs(rowSums(dune_hellinger^2) - 1)),
    sum(dune_hellinger < 0),
    min(dune_wisconsin),
    paste(
      sort(unique(as.vector(as.matrix(dune_pa)))),
      collapse = ";"
    ),
    all(is.finite(as.matrix(dune_rclr))),
    all(is.finite(as.matrix(dune_clr))),
    paste(range(dis_bray), collapse = ";"),
    paste(range(dis_jaccard), collapse = ";"),
    all(is.finite(dis_robust_aitchison))
  )
)
write.csv(
  preprocessing_audit,
  file.path(output_dir, "preprocessing-audit.csv"),
  row.names = FALSE
)

## BCI diversity, rarefaction, and group heterogeneity --------------------

H <- diversity(BCI)
shannon <- H
simpson <- diversity(BCI, index = "simpson")
invsimpson <- diversity(BCI, index = "inv")
unbiased_simpson <- simpson.unb(BCI)
fisher_alpha <- fisher.alpha(BCI)
observed_richness <- specnumber(BCI)
pielou_evenness <- H / log(observed_richness)

raremax <- min(rowSums(BCI))
rarefied_richness <- rarefy(BCI, sample = raremax)
rarefied_two <- rarefy(BCI, sample = 2)
rarefaction_rank_changes <- !all(
  rank(rarefied_richness) == rank(rarefied_two)
)
simpson_rarefy_range <- range(simpson - (rarefied_two - 1))

alpha_by_habitat <- with(
  BCI.env,
  tapply(observed_richness, Habitat, mean)
)
gamma_by_habitat <- with(
  BCI.env,
  specnumber(BCI, groups = Habitat)
)
beta_gamma_alpha <- gamma_by_habitat / alpha_by_habitat - 1

BCI_diversity <- data.frame(
  sample_id = rownames(BCI),
  Habitat = BCI.env$Habitat,
  individuals = rowSums(BCI),
  observed_richness = observed_richness,
  rarefied_richness = rarefied_richness,
  shannon = H,
  simpson = simpson,
  invsimpson = invsimpson,
  unbiased_simpson = unbiased_simpson,
  fisher_alpha = fisher_alpha,
  pielou_evenness = pielou_evenness
)
write.csv(
  BCI_diversity,
  file.path(data_dir, "bci-diversity.csv"),
  row.names = FALSE
)

alpha_habitat_summary <- aggregate(
  cbind(
    observed_richness,
    rarefied_richness,
    shannon,
    simpson,
    pielou_evenness
  ) ~ Habitat,
  data = BCI_diversity,
  FUN = mean
)
alpha_habitat_summary$gamma_richness <- gamma_by_habitat[
  as.character(alpha_habitat_summary$Habitat)
]
alpha_habitat_summary$gamma_alpha_minus_one <- beta_gamma_alpha[
  as.character(alpha_habitat_summary$Habitat)
]
write.csv(
  alpha_habitat_summary,
  file.path(output_dir, "bci-alpha-by-habitat.csv"),
  row.names = FALSE
)

BCI_accumulation <- specaccum(BCI, method = "exact")
BCI_pool <- specpool(BCI)
writeLines(
  capture.output(BCI_pool),
  file.path(output_dir, "bci-specpool.txt")
)
write.csv(
  data.frame(
    sites = BCI_accumulation$sites,
    richness = BCI_accumulation$richness,
    sd = BCI_accumulation$sd
  ),
  file.path(data_dir, "bci-species-accumulation.csv"),
  row.names = FALSE
)

## Dune DCA, NMDS, PERMANOVA, PERMDISP, constrained ordination ------------

dune_dca <- decorana(dune)
varespec_dca <- decorana(varespec)

set.seed(2026)
dune_nmds <- metaMDS(
  dune,
  distance = "bray",
  k = 2,
  try = 20,
  trymax = 20,
  trace = FALSE
)

nmds_site_scores <- cbind(
  sample_id = rownames(dune),
  scores(dune_nmds, display = "sites", choices = 1:2),
  dune.env
)
write.csv(
  nmds_site_scores,
  file.path(data_dir, "dune-nmds-sites.csv"),
  row.names = FALSE
)

nmds_species_scores <- data.frame(
  taxon = rownames(
    scores(dune_nmds, display = "species", choices = 1:2)
  ),
  scores(dune_nmds, display = "species", choices = 1:2),
  row.names = NULL,
  check.names = FALSE
)
write.csv(
  nmds_species_scores,
  file.path(data_dir, "dune-nmds-species.csv"),
  row.names = FALSE
)

set.seed(2026)
NMDS_envfit <- envfit(
  dune_nmds ~ A1 + Moisture + Management,
  data = dune.env,
  permutations = 999
)

set.seed(2026)
adonis_overall <- adonis2(
  dune ~ Management * A1,
  data = dune.env,
  permutations = 999
)

set.seed(2026)
adonis_terms <- adonis2(
  dune ~ Management * A1,
  data = dune.env,
  permutations = 999,
  by = "terms"
)

dune_dispersion <- betadisper(
  dis_bray,
  group = dune.env$Management
)
set.seed(2026)
dune_dispersion_test <- permutest(
  dune_dispersion,
  permutations = 999,
  pairwise = TRUE
)

cca_partial <- cca(
  dune ~ A1 + Management + Condition(Moisture),
  data = dune.env
)
set.seed(2026)
cca_partial_overall <- anova(
  cca_partial,
  permutations = 999
)
set.seed(2026)
cca_partial_terms <- anova(
  cca_partial,
  by = "term",
  permutations = 999
)
set.seed(2026)
cca_partial_margin <- anova(
  cca_partial,
  by = "margin",
  permutations = 999
)

cca_unconstrained <- cca(dune)
cca_envfit <- envfit(
  cca_unconstrained ~ Moisture + A1,
  data = dune.env,
  permutations = 0
)

variation_dune <- varpart(
  dune,
  ~ A1,
  ~ Moisture,
  ~ Management,
  data = dune.env,
  transfo = "hellinger"
)

variation_mite <- varpart(
  mite,
  mite.env,
  mite.pcnm,
  transfo = "hel"
)

set.seed(2026)
simper_management <- simper(
  dune,
  group = dune.env$Management,
  permutations = 99
)
simper_summary <- summary(simper_management, ordered = TRUE)

writeLines(
  capture.output(dune_dca),
  file.path(output_dir, "dune-dca.txt")
)
writeLines(
  capture.output(varespec_dca),
  file.path(output_dir, "varespec-dca.txt")
)
writeLines(
  capture.output(dune_nmds),
  file.path(output_dir, "dune-nmds.txt")
)
writeLines(
  capture.output(NMDS_envfit),
  file.path(output_dir, "dune-nmds-envfit.txt")
)
writeLines(
  capture.output(adonis_overall),
  file.path(output_dir, "adonis-overall.txt")
)
writeLines(
  capture.output(adonis_terms),
  file.path(output_dir, "adonis-terms.txt")
)
writeLines(
  capture.output(dune_dispersion_test),
  file.path(output_dir, "betadisper-permutest.txt")
)
writeLines(
  capture.output(cca_partial),
  file.path(output_dir, "dune-partial-cca.txt")
)
writeLines(
  capture.output(cca_partial_overall),
  file.path(output_dir, "dune-partial-cca-overall.txt")
)
writeLines(
  capture.output(cca_partial_terms),
  file.path(output_dir, "dune-partial-cca-terms.txt")
)
writeLines(
  capture.output(cca_partial_margin),
  file.path(output_dir, "dune-partial-cca-margin.txt")
)
writeLines(
  capture.output(cca_envfit),
  file.path(output_dir, "dune-cca-envfit.txt")
)
writeLines(
  capture.output(variation_dune),
  file.path(output_dir, "dune-varpart.txt")
)
writeLines(
  capture.output(variation_mite),
  file.path(output_dir, "mite-varpart.txt")
)

simper_rows <- lapply(
  names(simper_summary),
  function(contrast) {
    data.frame(
      contrast = contrast,
      taxon = rownames(simper_summary[[contrast]]),
      simper_summary[[contrast]],
      row.names = NULL,
      check.names = FALSE
    )
  }
)
simper_table <- do.call(rbind, simper_rows)
write.csv(
  simper_table,
  file.path(output_dir, "dune-simper.csv"),
  row.names = FALSE
)

simper_overall <- data.frame(
  contrast = names(simper_management),
  overall_bray_curtis = vapply(
    simper_management,
    function(x) x$overall,
    numeric(1L)
  )
)
write.csv(
  simper_overall,
  file.path(output_dir, "dune-simper-overall.csv"),
  row.names = FALSE
)

## Official expected values ------------------------------------------------

official_compare <- function(
    category,
    metric,
    expected,
    actual,
    tolerance,
    evidence) {
  absolute_difference <- abs(actual - expected)
  data.frame(
    category = category,
    metric = metric,
    official_value = expected,
    reproduced_value = actual,
    absolute_difference = absolute_difference,
    tolerance = tolerance,
    status = ifelse(
      absolute_difference <= tolerance,
      "MATCH",
      "DIFFERENT"
    ),
    official_evidence = evidence,
    stringsAsFactors = FALSE
  )
}

official_rows <- list()

official_alpha <- c(
  OldHigh = 85.75000,
  OldLow = 91.76923,
  OldSlope = 91.58333,
  Swamp = 94.00000,
  Young = 90.00000
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "BCI diversity",
  paste0("alpha[", names(official_alpha), "]"),
  as.numeric(official_alpha),
  as.numeric(alpha_by_habitat[names(official_alpha)]),
  1e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 3079-3082"
)

official_gamma <- c(
  OldHigh = 158,
  OldLow = 210,
  OldSlope = 183,
  Swamp = 128,
  Young = 117
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "BCI diversity",
  paste0("gamma[", names(official_gamma), "]"),
  as.numeric(official_gamma),
  as.numeric(gamma_by_habitat[names(official_gamma)]),
  0,
  "tests/Examples/vegan-Ex.Rout.save lines 3082-3085"
)

official_gamma_alpha <- c(
  OldHigh = 0.8425656,
  OldLow = 1.2883487,
  OldSlope = 0.9981802,
  Swamp = 0.3617021,
  Young = 0.3000000
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "BCI diversity",
  paste0("gamma/alpha-1[", names(official_gamma_alpha), "]"),
  as.numeric(official_gamma_alpha),
  as.numeric(beta_gamma_alpha[names(official_gamma_alpha)]),
  1e-6,
  "tests/Examples/vegan-Ex.Rout.save lines 3085-3089"
)

official_dca <- c(
  DCA1 = 0.5235,
  DCA2 = 0.3253,
  DCA3 = 0.20010,
  DCA4 = 0.19176
)
actual_dca <- varespec_dca$evals[1:4]
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "DCA",
  paste0("varespec eigenvalue ", names(official_dca)),
  as.numeric(official_dca),
  as.numeric(actual_dca[names(official_dca)]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 2635-2650"
)

official_rows[[length(official_rows) + 1L]] <- official_compare(
  "NMDS",
  "dune stress",
  0.1183186,
  as.numeric(dune_nmds$stress),
  1e-7,
  "tests/Examples/vegan-Ex.Rout.save lines 4443-4486"
)

official_adonis_expected <- data.frame(
  term = c("Management", "A1", "Management:A1", "Residual", "Total"),
  R2 = c(0.34161, 0.10256, 0.13705, 0.41878, 1.00000),
  F = c(3.2629, 2.9387, 1.3090, NA_real_, NA_real_),
  evidence = "tests/Examples/vegan-Ex.Rout.save lines 855-875"
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "PERMANOVA",
  paste0("R2 ", official_adonis_expected$term),
  official_adonis_expected$R2,
  as.numeric(adonis_terms[official_adonis_expected$term, "R2"]),
  5e-5,
  official_adonis_expected$evidence
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "PERMANOVA",
  paste0("pseudo-F ", official_adonis_expected$term[1:3]),
  as.numeric(official_adonis_expected$F[1:3]),
  as.numeric(adonis_terms[official_adonis_expected$term[1:3], "F"]),
  5e-4,
  official_adonis_expected$evidence[1:3]
)

official_rows[[length(official_rows) + 1L]] <- official_compare(
  "PERMDISP",
  "dune Management overall F",
  1.9506,
  as.numeric(dune_dispersion_test$tab[1, "F"]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 6449-6452"
)

official_cca_components <- c(
  Total = 2.1153,
  Conditional = 0.6283,
  Constrained = 0.5109,
  Unconstrained = 0.9761
)
actual_cca_components <- c(
  Total = cca_partial$tot.chi,
  Conditional = cca_partial$pCCA$tot.chi,
  Constrained = cca_partial$CCA$tot.chi,
  Unconstrained = cca_partial$CA$tot.chi
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "CCA",
  paste0("component ", names(official_cca_components)),
  as.numeric(official_cca_components),
  as.numeric(actual_cca_components[names(official_cca_components)]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 6746-6765"
)

official_cca_eigen <- c(
  CCA1 = 0.24932,
  CCA2 = 0.12090,
  CCA3 = 0.08160,
  CCA4 = 0.05904
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "CCA",
  paste0("eigenvalue ", names(official_cca_eigen)),
  as.numeric(official_cca_eigen),
  as.numeric(cca_partial$CCA$eig[names(official_cca_eigen)]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 6750-6760"
)

official_envfit <- c(
  A1 = 0.3104,
  Moisture = 0.4113
)
actual_envfit <- c(
  A1 = cca_envfit$vectors$r[["A1"]],
  Moisture = cca_envfit$factors$r[["Moisture"]]
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "envfit",
  paste0("r2 ", names(official_envfit)),
  as.numeric(official_envfit),
  as.numeric(actual_envfit[names(official_envfit)]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 3310-3347"
)

vp_ind <- variation_mite$part$indfract
official_vp <- c(
  a = 0.09141,
  b = 0.10124,
  c = 0.34530,
  d = 0.46206
)
actual_vp <- setNames(
  vp_ind$Adj.R.square[1:4],
  c("a", "b", "c", "d")
)
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "Variation partitioning",
  paste0("mite adjusted R2 ", names(official_vp)),
  as.numeric(official_vp),
  as.numeric(actual_vp[names(official_vp)]),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 8408-8428"
)

official_simper_sf_bf <- c(
  Agrostol = 0.06137,
  Alopgeni = 0.05267,
  Lolipere = 0.04812,
  Trifrepe = 0.04630,
  Poatriv = 0.04602
)
actual_simper <- simper_management[["SF_BF"]]$average[
  names(official_simper_sf_bf)
]
official_rows[[length(official_rows) + 1L]] <- official_compare(
  "SIMPER",
  paste0("SF_BF average contribution ", names(official_simper_sf_bf)),
  as.numeric(official_simper_sf_bf),
  as.numeric(actual_simper),
  5e-5,
  "tests/Examples/vegan-Ex.Rout.save lines 7308-7315"
)

official_comparison <- do.call(rbind, official_rows)
write.csv(
  official_comparison,
  file.path(output_dir, "official-reproduction-comparison.csv"),
  row.names = FALSE
)

comparison_summary <- data.frame(
  total_checks = nrow(official_comparison),
  matches = sum(official_comparison$status == "MATCH"),
  differences = sum(official_comparison$status == "DIFFERENT"),
  maximum_absolute_difference = max(
    official_comparison$absolute_difference
  )
)
write.csv(
  comparison_summary,
  file.path(output_dir, "official-reproduction-summary.csv"),
  row.names = FALSE
)

## Figures ----------------------------------------------------------------

png(
  file.path(figure_dir, "01-bci-rarefaction.png"),
  width = 1600,
  height = 1000,
  res = 160
)
rarecurve(
  BCI,
  step = 100,
  sample = raremax,
  col = as.numeric(BCI.env$Habitat),
  cex = 0.5,
  xlab = "Number of individuals",
  ylab = "Expected species richness"
)
title("BCI rarefaction curves")
abline(v = raremax, lty = 2, col = "grey40")
dev.off()

png(
  file.path(figure_dir, "02-bci-alpha-by-habitat.png"),
  width = 1600,
  height = 900,
  res = 160
)
op <- par(mfrow = c(1, 2), mar = c(5, 4, 3, 1))
boxplot(
  split(shannon, BCI.env$Habitat),
  las = 2,
  col = "lightblue",
  ylab = "Shannon diversity",
  xlab = "",
  main = "BCI Shannon diversity"
)
boxplot(
  split(rarefied_richness, BCI.env$Habitat),
  las = 2,
  col = "wheat",
  ylab = "Rarefied richness",
  xlab = "",
  main = paste("Rarefied to", raremax, "individuals")
)
par(op)
dev.off()

png(
  file.path(figure_dir, "03-dune-nmds.png"),
  width = 1600,
  height = 1100,
  res = 160
)
plot(
  dune_nmds,
  type = "n",
  main = paste0("Dune NMDS (stress = ", round(dune_nmds$stress, 4), ")")
)
points(
  dune_nmds,
  display = "sites",
  pch = 21,
  bg = as.numeric(dune.env$Management),
  cex = 1.2
)
ordiellipse(
  dune_nmds,
  groups = dune.env$Management,
  kind = "ehull",
  label = TRUE
)
text(
  dune_nmds,
  display = "species",
  cex = 0.55,
  col = "grey35"
)
dev.off()

png(
  file.path(figure_dir, "04-dune-partial-cca.png"),
  width = 1600,
  height = 1100,
  res = 160
)
plot(
  cca_partial,
  type = "n",
  main = "Dune partial CCA: A1 + Management | Moisture"
)
points(
  cca_partial,
  display = "sites",
  pch = 21,
  bg = as.numeric(dune.env$Management),
  cex = 1.1
)
text(
  cca_partial,
  display = "species",
  cex = 0.55,
  col = "grey35"
)
dev.off()

png(
  file.path(figure_dir, "05-dune-permdips.png"),
  width = 1600,
  height = 900,
  res = 160
)
op <- par(mfrow = c(1, 2), mar = c(5, 4, 3, 1))
plot(
  dune_dispersion,
  main = "Distances to Management spatial medians"
)
boxplot(
  dune_dispersion,
  las = 2,
  main = "Dispersion by Management"
)
par(op)
dev.off()

png(
  file.path(figure_dir, "06-mite-varpart.png"),
  width = 1200,
  height = 1000,
  res = 160
)
plot(
  variation_mite,
  bg = c("lightblue", "wheat"),
  Xnames = c("Environment", "PCNM"),
  main = "Mite community variation partitioning"
)
dev.off()

png(
  file.path(figure_dir, "07-dune-simper.png"),
  width = 1800,
  height = 1400,
  res = 160
)
contrasts <- names(simper_summary)
op <- par(mfrow = c(2, 3), mar = c(7, 4, 3, 1))
for (contrast in contrasts) {
  one <- simper_summary[[contrast]]
  one <- head(one[order(one$average, decreasing = TRUE), ], 8)
  barplot(
    rev(one$average),
    names.arg = rev(rownames(one)),
    horiz = TRUE,
    las = 1,
    main = contrast,
    xlab = "Average Bray-Curtis contribution",
    cex.names = 0.7
  )
}
par(op)
dev.off()

## Machine-readable results ------------------------------------------------

results <- list(
  vegan_version = as.character(packageVersion("vegan")),
  dataset_audit = dataset_audit,
  preprocessing_audit = preprocessing_audit,
  bci = list(
    raremax = raremax,
    alpha_by_habitat = alpha_by_habitat,
    gamma_by_habitat = gamma_by_habitat,
    gamma_alpha_minus_one = beta_gamma_alpha,
    rarefaction_rank_changes = rarefaction_rank_changes,
    simpson_rarefy_range = simpson_rarefy_range,
    accumulation = BCI_accumulation,
    specpool = BCI_pool
  ),
  ordination = list(
    dune_dca = dune_dca,
    varespec_dca = varespec_dca,
    dune_nmds = dune_nmds,
    nmds_envfit = NMDS_envfit,
    adonis_overall = adonis_overall,
    adonis_terms = adonis_terms,
    dispersion = dune_dispersion,
    dispersion_test = dune_dispersion_test,
    cca_partial = cca_partial,
    cca_partial_overall = cca_partial_overall,
    cca_partial_terms = cca_partial_terms,
    cca_partial_margin = cca_partial_margin,
    cca_envfit = cca_envfit,
    variation_dune = variation_dune,
    variation_mite = variation_mite,
    simper_management = simper_management
  ),
  official_comparison = official_comparison,
  comparison_summary = comparison_summary
)
saveRDS(results, file.path(output_dir, "vegan-case-study-results.rds"))

cat("vegan version:", as.character(packageVersion("vegan")), "\n")
cat("Official checks:", comparison_summary$matches, "of",
    comparison_summary$total_checks, "matched.\n")
cat(
  "Maximum absolute difference:",
  comparison_summary$maximum_absolute_difference,
  "\n"
)
cat("Analysis complete:", normalizePath(output_dir), "\n")
