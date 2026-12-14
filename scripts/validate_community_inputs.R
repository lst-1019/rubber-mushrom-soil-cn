#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)

get_argument <- function(flag, required = TRUE, default = NULL) {
  index <- match(flag, args)
  if (is.na(index)) {
    if (required) {
      stop("Missing required argument: ", flag, call. = FALSE)
    }
    return(default)
  }
  if (index == length(args)) {
    stop("No value supplied after ", flag, call. = FALSE)
  }
  args[[index + 1L]]
}

community_file <- get_argument("--community")
metadata_file <- get_argument("--metadata", required = FALSE)
sample_id_column <- get_argument(
  "--sample-id",
  required = FALSE,
  default = "sample_id"
)

community <- utils::read.csv(
  community_file,
  row.names = 1,
  check.names = FALSE,
  na.strings = c("", "NA")
)

if (nrow(community) == 0L || ncol(community) == 0L) {
  stop("The community table must have rows and columns.", call. = FALSE)
}

non_numeric <- names(community)[
  !vapply(community, is.numeric, logical(1L))
]
if (length(non_numeric) > 0L) {
  stop(
    "Community columns must all be numeric. Non-numeric columns: ",
    paste(non_numeric, collapse = ", "),
    call. = FALSE
  )
}

community <- as.matrix(community)
storage.mode(community) <- "double"

if (anyNA(community)) {
  stop("The community matrix contains missing values.", call. = FALSE)
}
if (any(!is.finite(community))) {
  stop("The community matrix contains non-finite values.", call. = FALSE)
}
if (any(community < 0)) {
  stop(
    "The community matrix contains negative values. ",
    "Community abundance workflows in this skill expect non-negative data.",
    call. = FALSE
  )
}
if (is.null(rownames(community)) ||
    anyDuplicated(rownames(community)) > 0L) {
  stop("Sample row names must be present and unique.", call. = FALSE)
}
if (anyDuplicated(colnames(community)) > 0L) {
  stop("Feature column names must be unique.", call. = FALSE)
}

empty_samples <- names(which(rowSums(community) == 0))
empty_features <- names(which(colSums(community) == 0))
if (length(empty_samples) > 0L) {
  stop(
    "Empty samples detected: ",
    paste(empty_samples, collapse = ", "),
    ". Remove or justify them before vegan ordination.",
    call. = FALSE
  )
}
if (length(empty_features) > 0L) {
  stop(
    "All-zero features detected: ",
    paste(empty_features, collapse = ", "),
    ". Remove them before distance calculation.",
    call. = FALSE
  )
}

cat("Community table audit\n")
cat("---------------------\n")
cat("File:", community_file, "\n")
cat("Samples:", nrow(community), "\n")
cat("Features:", ncol(community), "\n")
cat("Minimum value:", min(community), "\n")
cat("Maximum value:", max(community), "\n")
cat("Sample-total range:", paste(range(rowSums(community)), collapse = " to "), "\n")
cat("Feature-total range:", paste(range(colSums(community)), collapse = " to "), "\n")

if (!is.null(metadata_file)) {
  metadata <- utils::read.csv(
    metadata_file,
    check.names = FALSE,
    na.strings = c("", "NA")
  )

  if (!sample_id_column %in% names(metadata)) {
    stop(
      "Metadata does not contain the sample-id column: ",
      sample_id_column,
      call. = FALSE
    )
  }

  metadata_ids <- as.character(metadata[[sample_id_column]])
  if (anyDuplicated(metadata_ids) > 0L) {
    stop("Metadata sample identifiers must be unique.", call. = FALSE)
  }
  if (!identical(rownames(community), metadata_ids)) {
    stop(
      "Community row names and metadata sample identifiers must match exactly ",
      "and be in the same order. Current validation intentionally avoids ",
      "silent reordering.",
      call. = FALSE
    )
  }

  cat("Metadata rows:", nrow(metadata), "\n")
  cat("Sample alignment: OK\n")
  cat(
    "Metadata variables:",
    paste(setdiff(names(metadata), sample_id_column), collapse = ", "),
    "\n"
  )
}

cat("Validation: PASS\n")

