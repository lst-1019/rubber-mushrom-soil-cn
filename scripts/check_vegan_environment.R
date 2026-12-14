#!/usr/bin/env Rscript

if (!requireNamespace("vegan", quietly = TRUE)) {
  stop(
    "The vegan package is not installed.\n",
    "Install the current release with install.packages(\"vegan\"), ",
    "or follow the official README for the development version.",
    call. = FALSE
  )
}

vegan_version <- utils::packageVersion("vegan")
cat("R version:", R.version.string, "\n")
cat("vegan version:", as.character(vegan_version), "\n")

if (utils::compareVersion(
  as.character(vegan_version),
  "2.8-0"
) < 0L) {
  warning(
    "This skill was validated against vegan 2.8-0. ",
    "Check help pages for any version-specific argument changes.",
    call. = FALSE
  )
}

cat("\nRecommended citation:\n")
print(utils::citation("vegan"))

cat("\nAvailable official vignettes:\n")
print(utils::vignette(package = "vegan")$results[, "Item"])

