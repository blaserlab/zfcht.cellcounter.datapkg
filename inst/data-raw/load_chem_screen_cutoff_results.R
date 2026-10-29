library(tidyverse)

load_cs_cutoff_per_img_metrics <- function(cutoff_csv,
                                           combo_dirs = NULL,
                                           split_dirs = c(
                                             normal = "full_img_split",
                                             large = "large_img_split"
                                           ),
                                           error_on_missing_metrics = FALSE,
                                           additional_metric_sets = NULL) {
  if (!file.exists(cutoff_csv)) {
    stop("cutoff_csv does not exist: ", cutoff_csv, call. = FALSE)
  }

  summary_df <- utils::read.csv(
    cutoff_csv,
    stringsAsFactors = FALSE,
    check.names = FALSE
  )

  required_cols <- c(
    "exp_name", "combo_idx", "variant_name", "split_cutoff",
    "best_model_path", "tail_split_cutoff"
  )
  missing_cols <- setdiff(required_cols, names(summary_df))
  if (length(missing_cols) > 0) {
    stop(
      "cutoff_csv is missing required column(s): ",
      paste(missing_cols, collapse = ", "),
      call. = FALSE
    )
  }

  combo_dirs <- resolve_combo_dirs(combo_dirs, cutoff_csv, summary_df)

  combo_keys <- combo_key(combo_dirs)
  valid_combo_dirs <- !is.na(combo_keys) & nzchar(combo_keys)
  combo_dir_by_key <- stats::setNames(
    combo_dirs[valid_combo_dirs],
    combo_keys[valid_combo_dirs]
  )

  pieces <- list()
  piece_idx <- 0L

  for (row_idx in seq_len(nrow(summary_df))) {
    row <- summary_df[row_idx, , drop = FALSE]
    key <- sprintf("%03d", as.integer(row$combo_idx))
    combo_dir <- unname(combo_dir_by_key[key])

    if (is.na(combo_dir) || !nzchar(combo_dir) || !dir.exists(combo_dir)) {
      warning("Skipping combo ", key, ": combo directory not found", call. = FALSE)
      next
    }

    for (split_label in names(split_dirs)) {
      split_dir_name <- unname(split_dirs[[split_label]])
      split_path <- file.path(combo_dir, split_dir_name)

      if (!dir.exists(split_path)) {
        next
      }

      json_path <- first_matching_file(split_path, "^best_Unet.*\\.json$")
      metrics_path <- first_matching_file(split_path, "_per_img_dice_met\\.csv$")

      if (is.na(metrics_path)) {
        msg <- paste0(
          "No *_per_img_dice_met.csv file found for combo ", key,
          " in ", split_path
        )
        if (isTRUE(error_on_missing_metrics)) {
          stop(msg, call. = FALSE)
        }
        warning(msg, call. = FALSE)
        next
      }

      train_size <- NA
      if (!is.na(json_path)) {
        train_size <- read_train_size(json_path)
      } else {
        warning(
          "No best_Unet*.json file found for combo ", key, " in ", split_path,
          call. = FALSE
        )
      }

      metrics_df <- utils::read.csv(
        metrics_path,
        stringsAsFactors = FALSE,
        check.names = FALSE
      )

      metrics_df$exp_name <- row$exp_name
      metrics_df$combo_idx <- row$combo_idx
      metrics_df$variant_name <- row$variant_name
      metrics_df$split_cutoff <- row$split_cutoff
      metrics_df$tail_split_cutoff <- row$tail_split_cutoff
      metrics_df$split_size <- split_label
      metrics_df$split_dir <- split_dir_name
      metrics_df$train_size <- train_size
      metrics_df$metrics_csv <- metrics_path
      metrics_df$metadata_json <- ifelse(is.na(json_path), NA_character_, json_path)
      metrics_df$additional_metric_set <- FALSE

      piece_idx <- piece_idx + 1L
      pieces[[piece_idx]] <- metrics_df
    }
  }

  additional_pieces <- load_additional_metric_sets(additional_metric_sets)
  if (length(additional_pieces) > 0) {
    pieces <- c(pieces, additional_pieces)
  }

  if (length(pieces) == 0) {
    return(data.frame())
  }

  base::do.call(rbind_with_all_columns, pieces)
}

load_additional_metric_sets <- function(additional_metric_sets) {
  if (is.null(additional_metric_sets)) {
    return(list())
  }

  entries <- normalize_additional_metric_sets(additional_metric_sets)
  lapply(seq_along(entries), function(entry_idx) {
    entry <- entries[[entry_idx]]
    metrics_path <- get_entry_value(
      entry,
      c("per_img_dice_met_csv", "metrics_csv", "metrics_path"),
      entry_idx
    )
    json_path <- get_entry_value(
      entry,
      c("best_json", "metadata_json", "json_path"),
      entry_idx
    )
    tail_split_cutoff <- get_entry_value(
      entry,
      "tail_split_cutoff",
      entry_idx
    )
    split_size <- get_entry_value(entry, "split_size", entry_idx)
    split_dir <- get_entry_value(entry, "split_dir", entry_idx, required = FALSE)

    metrics_path <- normalizePath(metrics_path, winslash = "/", mustWork = FALSE)
    json_path <- normalizePath(json_path, winslash = "/", mustWork = FALSE)

    if (!file.exists(metrics_path)) {
      stop(
        "additional_metric_sets[[", entry_idx,
        "]] metrics CSV does not exist: ", metrics_path,
        call. = FALSE
      )
    }
    if (!file.exists(json_path)) {
      stop(
        "additional_metric_sets[[", entry_idx,
        "]] JSON does not exist: ", json_path,
        call. = FALSE
      )
    }

    metrics_df <- utils::read.csv(
      metrics_path,
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    metrics_df$tail_split_cutoff <- tail_split_cutoff
    metrics_df$split_size <- split_size
    metrics_df$split_dir <- ifelse(is.null(split_dir), NA_character_, split_dir)
    metrics_df$train_size <- read_train_size(json_path)
    metrics_df$metrics_csv <- metrics_path
    metrics_df$metadata_json <- json_path
    metrics_df$additional_metric_set <- TRUE

    metrics_df
  })
}

normalize_additional_metric_sets <- function(additional_metric_sets) {
  if (is.data.frame(additional_metric_sets)) {
    return(lapply(seq_len(nrow(additional_metric_sets)), function(row_idx) {
      additional_metric_sets[row_idx, , drop = FALSE]
    }))
  }

  if (!is.list(additional_metric_sets)) {
    stop("additional_metric_sets must be a list or data frame", call. = FALSE)
  }

  if (is_single_additional_metric_set(additional_metric_sets)) {
    return(list(additional_metric_sets))
  }

  additional_metric_sets
}

is_single_additional_metric_set <- function(entry) {
  entry_names <- names(entry)
  if (is.null(entry_names)) {
    return(FALSE)
  }

  any(c("per_img_dice_met_csv", "metrics_csv", "metrics_path") %in% entry_names)
}

get_entry_value <- function(entry, field_names, entry_idx, required = TRUE) {
  entry_names <- names(entry)
  matched_names <- intersect(field_names, entry_names)

  if (length(matched_names) == 0) {
    if (required) {
      stop(
        "additional_metric_sets[[", entry_idx,
        "]] is missing required field(s): ",
        paste(field_names, collapse = " or "),
        call. = FALSE
      )
    }
    return(NULL)
  }

  value <- entry[[matched_names[[1]]]]
  if (length(value) == 0 || is.na(value[[1]])) {
    if (required) {
      stop(
        "additional_metric_sets[[", entry_idx,
        "]] has an empty required field: ", matched_names[[1]],
        call. = FALSE
      )
    }
    return(NULL)
  }

  value[[1]]
}


resolve_combo_dirs <- function(combo_dirs, cutoff_csv, summary_df) {
  candidates <- character()

  if (!is.null(combo_dirs)) {
    normalized_combo_dirs <- normalizePath(
      combo_dirs,
      winslash = "/",
      mustWork = FALSE
    )
    expanded_combo_dirs <- unlist(
      lapply(normalized_combo_dirs, expand_combo_dir_candidates),
      use.names = FALSE
    )
    candidates <- c(candidates, expanded_combo_dirs)
  }

  # Prefer directories beside the actual cutoff CSV because that path reflects
  # the caller's mounted filesystem (for example ~/network/X/...) even when
  # best_model_path values were written from a different machine mount.
  candidates <- c(
    candidates,
    discover_combo_dirs(
      dirname(normalizePath(cutoff_csv, winslash = "/", mustWork = FALSE)),
      summary_df$combo_idx
    ),
    derive_combo_dirs(summary_df$best_model_path)
  )

  candidates <- unique(candidates[nzchar(candidates) & !is.na(candidates)])

  # Keep existing directories first so duplicate combo keys resolve to usable
  # paths before any non-existent fallback candidates.
  c(candidates[dir.exists(candidates)], candidates[!dir.exists(candidates)])
}

expand_combo_dir_candidates <- function(path) {
  key <- combo_key(path)
  candidates <- c(path, sub("(__combo_[0-9]+)__.*$", "\\1", path))

  parent <- dirname(path)
  if (!is.na(key) && nzchar(key) && dir.exists(parent)) {
    sibling_matches <- list.files(
      parent,
      pattern = paste0("combo_", key, "($|__).*"),
      full.names = TRUE,
      ignore.case = TRUE
    )

    # Prefer aggregate directories ending in __combo_000 over variant-suffixed
    # directories ending in __combo_000__variant_name.
    aggregate_match <- grepl(paste0("__combo_", key, "$"), sibling_matches)
    sibling_matches <- c(
      sibling_matches[aggregate_match],
      sibling_matches[!aggregate_match]
    )
    candidates <- c(sibling_matches, candidates)
  }

  unique(candidates[nzchar(candidates) & !is.na(candidates)])
}

# Derive combo directory paths from best_model_path values by removing the split
# directory and everything below it.
derive_combo_dirs <- function(best_model_paths) {
  paths <- normalizePath(best_model_paths, winslash = "/", mustWork = FALSE)
  paths <- sub("/(full_img_split|large_img_split)(/.*)?$", "", paths)

  # Some sweeps write best_model_path under directories named
  #   <exp>__combo_000__<variant>
  # while the aggregate outputs are stored beside them as
  #   <exp>__combo_000.
  # Return both forms, preferring the unsuffixed aggregate directory when it
  # exists or was explicitly supplied by the caller.
  unsuffixed_paths <- sub("(__combo_[0-9]+)__.*$", "\\1", paths)
  candidates <- as.vector(rbind(unsuffixed_paths, paths))
  unique(candidates[nzchar(candidates) & !is.na(candidates)])
}

discover_combo_dirs <- function(base_dir, combo_indices) {
  if (!dir.exists(base_dir)) {
    return(character())
  }

  keys <- sprintf("%03d", as.integer(combo_indices))
  unlist(lapply(keys, function(key) {
    matches <- list.files(
      base_dir,
      pattern = paste0("combo_", key, "($|__).*"),
      full.names = TRUE,
      ignore.case = TRUE
    )
    aggregate_match <- grepl(paste0("__combo_", key, "$"), matches)
    c(matches[aggregate_match], matches[!aggregate_match])
  }), use.names = FALSE)
}

combo_key <- function(paths) {
  keys <- rep(NA_character_, length(paths))
  matches <- regexpr("combo_([0-9]+)", paths)
  has_match <- matches > 0

  if (any(has_match)) {
    matched_text <- regmatches(
      paths[has_match],
      regexpr("combo_([0-9]+)", paths[has_match])
    )
    keys[has_match] <- sprintf(
      "%03d",
      as.integer(sub("combo_", "", matched_text))
    )
  }

  keys
}

first_matching_file <- function(dir_path, pattern) {
  matches <- list.files(
    dir_path,
    pattern = pattern,
    full.names = TRUE,
    ignore.case = TRUE
  )
  if (length(matches) == 0) {
    return(NA_character_)
  }
  matches[[1]]
}

read_train_size <- function(json_path) {
  if (requireNamespace("jsonlite", quietly = TRUE)) {
    json <- jsonlite::fromJSON(json_path)
    if (!is.null(json$train_size)) {
      return(json$train_size)
    }
  }

  text <- paste(readLines(json_path, warn = FALSE), collapse = "\n")
  match <- regexec('"train_size"[[:space:]]*:[[:space:]]*([0-9]+)', text)
  value <- regmatches(text, match)[[1]]
  if (length(value) >= 2) {
    return(as.integer(value[[2]]))
  }

  warning("train_size not found in ", json_path, call. = FALSE)
  NA_integer_
}

rbind_with_all_columns <- function(...) {
  dfs <- list(...)
  all_names <- unique(unlist(lapply(dfs, names), use.names = FALSE))
  dfs <- lapply(dfs, function(df) {
    missing_names <- setdiff(all_names, names(df))
    for (name in missing_names) {
      df[[name]] <- NA
    }
    df[all_names]
  })
  do.call(base::rbind, dfs)
}

fp_base <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/cht_training/chem_screen_cutoff_sweep_from_scratch"
cs_output_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/cht_training/chem_screen/chem_screen_cht__combo_007"
cutoff <- file.path(fp_base, "cs_cutoff_results.csv")
cs_notlarge_df = file.path(cs_output_dir, "full_img_split", "full_img_split_pick_red_original_rotation_tested_04_07_2026_per_img_dice_met.csv")
cs_large_df = file.path(cs_output_dir, "large_img_split", "large_img_split_pick_red_original_rotation_tested_04_07_2026_per_img_dice_met.csv")
cs_notlarge_json = file.path(cs_output_dir, "full_img_split", "best_Unet_tail_pick_red_original_rotation_04072026.json")
cs_large_json = file.path(cs_output_dir, "large_img_split", "best_Unet_tail_pick_red_original_rotation_04072026.json")

# five from-scratch sweep runs (tail_split_cutoff 1808, 1936, 2512, 2704, 3008)
combos <- file.path(fp_base, sprintf("combo_%03d", 0:4))

# the 2048 cutoff comes from a separate run (chem_screen_cht__combo_007), with
# one entry per split
other_runs <- list(
  list(
    per_img_dice_met_csv = cs_notlarge_df,
    best_json = cs_notlarge_json,
    tail_split_cutoff = 2048,
    split_size = "normal",
    split_dir = "full_img_split"
  ),
  list(
    per_img_dice_met_csv = cs_large_df,
    best_json = cs_large_json,
    tail_split_cutoff = 2048,
    split_size = "large",
    split_dir = "large_img_split"
  )
)

cs_cutoff_metrics <- load_cs_cutoff_per_img_metrics(
  cutoff_csv = cutoff,
  combo_dirs = combos,
  additional_metric_sets = other_runs
) |>
  tidyr::pivot_longer(
    cols = c(cell_detected_frac, single_dice),
    names_to = "metric",
    values_to = "score"
  ) |>
  dplyr::group_by(tail_split_cutoff, metric, split_size) |>
  dplyr::summarise(
    mean_score = mean(score, na.rm = TRUE),
    se_score = sd(score, na.rm = TRUE) / sqrt(sum(!is.na(score))),
    n = sum(!is.na(score)),
    .groups = "drop"
  )
save(cs_cutoff_metrics, file = "data/cs_cutoff_metrics.rda")

