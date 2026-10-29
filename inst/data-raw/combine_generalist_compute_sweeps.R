library(tidyverse)
# Helpers for combining generalist benchmark CSV outputs.
#
# Source this file from an analysis script, call combine_generalist_benchmark_csvs(),
# and assign/save the returned data object yourself. Example:
#
#   source("R/combine_generalist_oom_sweep_csvs.R")
#   benchmark_df <- combine_generalist_benchmark_csvs(
#     root_dir = "/path/to/compute_benchmarks",
#     csv_grep = "_throughput_sweep.*\\.csv$",
#     plan_csv = "/path/to/generalist_benchmarks.csv",
#     patch_counts_csv = "/path/to/patch_counts.csv"
#   )
#   saveRDS(benchmark_df, "combined_generalist_benchmark.rds")
#
# Expected benchmark directory layout from benchmark_generalist_compute_template.sh:
#   <root_dir>/<strategy>/<dataset_name>/<input_scope>/<comparison>/*.csv
# root_dir can also be one of the leaf comparison directories, for example:
#   X:/Labs/Blaser/share/.../compute_benchmarks/cellpose-sam/combined/patches/main
#
# Optional patch_counts_csv columns:
#   dataset_name,input_scope,n_patches,n_full_imgs
# or:
#   dataset_name,input_scope,patches_per_full_img

.combine_generalist_normalize_names <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("(^_+|_+$)", "", x)
}

.combine_generalist_normalize_input_scope <- function(x) {
  raw <- tolower(trimws(as.character(x)))
  normalized <- gsub("[^a-z0-9]+", "_", raw)
  normalized <- gsub("(^_+|_+$)", "", normalized)

  out <- rep(NA_character_, length(normalized))
  out[normalized %in% c("full", "full_img", "full_imgs", "full_image", "full_images", "full_img_split")] <- "full_img"
  out[normalized %in% c("patch", "patches")] <- "patches"
  out[normalized %in% c("cht", "cht_region", "cht_regions")] <- "cht"
  out[is.na(x) | raw == ""] <- NA_character_

  unexpected <- unique(normalized[is.na(out) & !is.na(normalized) & normalized != ""])
  if (length(unexpected)) {
    stop(
      "Unexpected input_scope value(s): ",
      paste(unexpected, collapse = ", "),
      ". Expected values that map to one of: full_img, patches, cht.",
      call. = FALSE
    )
  }

  out
}

.combine_generalist_normalize_path <- function(path, must_work = TRUE) {
  normalizePath(path.expand(path), winslash = "/", mustWork = must_work)
}

.combine_generalist_path_parts <- function(path) {
  path <- gsub("\\\\+", "/", path)
  path <- gsub("/+", "/", path)
  strsplit(path, "/", fixed = TRUE)[[1]]
}

.combine_generalist_read_csv_lower <- function(path) {
  dat <- read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  names(dat) <- .combine_generalist_normalize_names(names(dat))
  dat
}

.combine_generalist_key_join <- function(x, y, keys) {
  missing_y <- setdiff(keys, names(y))
  if (length(missing_y)) {
    stop("Join table missing column(s): ", paste(missing_y, collapse = ", "), call. = FALSE)
  }
  merge(x, y, by = keys, all.x = TRUE, sort = FALSE)
}

.combine_generalist_infer_metadata_from_path <- function(csv_file, root_dir) {
  full <- .combine_generalist_normalize_path(csv_file)
  root <- .combine_generalist_normalize_path(root_dir)
  rel <- full

  if (startsWith(rel, root)) {
    rel <- substring(rel, nchar(root) + 1L)
    rel <- sub("^[/\\\\]+", "", rel)
  }

  rel_parts <- .combine_generalist_path_parts(rel)
  full_parts <- .combine_generalist_path_parts(full)
  rel_n <- length(rel_parts)
  full_n <- length(full_parts)

  infer_from_parts <- function(parts) {
    n <- length(parts)

    out <- list(
      strategy = NA_character_,
      dataset_name = NA_character_,
      input_scope = NA_character_,
      comparison_dir = NA_character_
    )

    if (n < 2) {
      return(out)
    }

    csv_parent <- parts[[n - 1]]

    # Standard layout:
    # <strategy>/<dataset_name>/<input_scope>/<main|throughput>/*.csv
    if (csv_parent %in% c("main", "throughput")) {
      out$comparison_dir <- csv_parent

      if (n >= 5) {
        out$input_scope <- parts[[n - 2]]
        out$dataset_name <- parts[[n - 3]]
        out$strategy <- parts[[n - 4]]
      }

      # Fallback layout:
      # <strategy>/<dataset_name>/<input_scope>/*.csv
      # No explicit main/throughput folder.
    } else {
      out$comparison_dir <- NA_character_

      if (n >= 4) {
        out$input_scope <- parts[[n - 1]]
        out$dataset_name <- parts[[n - 2]]
        out$strategy <- parts[[n - 3]]
      }
    }

    out
  }

  full_meta <- infer_from_parts(full_parts)
  rel_meta <- infer_from_parts(rel_parts)

  list(
    strategy = dplyr::coalesce(rel_meta$strategy, full_meta$strategy),
    dataset_name = dplyr::coalesce(rel_meta$dataset_name, full_meta$dataset_name),
    input_scope = dplyr::coalesce(rel_meta$input_scope, full_meta$input_scope),
    comparison_dir = dplyr::coalesce(rel_meta$comparison_dir, full_meta$comparison_dir),
    benchmark_table = sub("\\.csv$", "", basename(csv_file), ignore.case = TRUE)
  )
}

.combine_generalist_coalesce_column <- function(dat, column, fallback) {
  if (!column %in% names(dat)) dat[[column]] <- fallback
  missing <- is.na(dat[[column]]) | dat[[column]] == ""
  dat[[column]][missing] <- fallback[missing]
  dat[[column]]
}

.combine_generalist_bind_rows <- function(rows) {
  all_cols <- unique(unlist(lapply(rows, names), use.names = FALSE))
  rows <- lapply(rows, function(dat) {
    missing <- setdiff(all_cols, names(dat))
    for (column in missing) dat[[column]] <- NA
    dat[all_cols]
  })
  do.call(rbind, rows)
}

#' Combine generalist benchmark CSVs into one data frame.
#'
#' @param root_dir Directory containing saved benchmark directories.
#' @param csv_grep Regular expression used to select CSV files by basename.
#'   Defaults to latency CSVs. Use e.g. `"(_throughput_sweep|_fastest_stable).*\\.csv$"`
#'   for the OOM/throughput sweep outputs.
#' @param plan_csv Optional launcher/benchmark-plan CSV with STRATEGY,RUN_JSON,DATASET_NAME,INPUT_SCOPE.
#' @param launcher_csv Optional alias for plan_csv. If supplied, this is used as the launcher CSV.
#' @param patch_counts_csv Optional CSV with patch-count metadata for full-image-equivalent metrics.
#'   The returned input_scope column is normalized to one of: full_img, patches, cht.
#' @param exclude_grep Regular expression for paths to exclude.
#' @param save_rds Optional file path. If provided, the returned data frame is also saved with saveRDS().
#' @param write_csv Optional file path. If provided, the returned data frame is also written with write.csv().
#'
#' @return A data.frame with lower-case column names plus source_file, benchmark_table,
#'   strategy, run_json, dataset_name, and input_scope.
combine_generalist_benchmark_csvs <- function(root_dir = ".",
                                              csv_grep = "_latency.*\\.csv$",
                                              plan_csv = NULL,
                                              launcher_csv = NULL,
                                              patch_counts_csv = NULL,
                                              exclude_grep = "(^|[/\\\\])_input_copies([/\\\\]|$)",
                                              save_rds = NULL,
                                              write_csv = NULL) {
  root_dir <- .combine_generalist_normalize_path(root_dir)
  if (!is.null(launcher_csv) && !is.na(launcher_csv) && nzchar(launcher_csv)) {
    plan_csv <- launcher_csv
  }
  csv_files <- list.files(root_dir, pattern = "\\.csv$", recursive = TRUE, full.names = TRUE)

  if (!is.null(exclude_grep) && !is.na(exclude_grep) && nzchar(exclude_grep)) {
    csv_files <- csv_files[!grepl(exclude_grep, csv_files)]
  }
  csv_files <- csv_files[grepl(csv_grep, basename(csv_files), ignore.case = TRUE)]

  if (!length(csv_files)) {
    stop("No CSV files matching csv_grep=", csv_grep, " found under ", root_dir, call. = FALSE)
  }

  rows <- lapply(csv_files, function(csv_file) {
    dat <- .combine_generalist_read_csv_lower(csv_file)
    meta <- as.data.frame(.combine_generalist_infer_metadata_from_path(csv_file, root_dir),
                          stringsAsFactors = FALSE)
    meta <- meta[rep(1, nrow(dat)), , drop = FALSE]
    dat$source_file <- .combine_generalist_normalize_path(csv_file)
    dat$strategy <- .combine_generalist_coalesce_column(dat, "strategy", meta$strategy)
    dat$dataset_name <- .combine_generalist_coalesce_column(dat, "dataset_name", meta$dataset_name)
    # Do not trust input_scope from the benchmark output CSV itself; use the
    # launcher/path scope so the returned values match launcher_csv$INPUT_SCOPE.
    dat$input_scope <- .combine_generalist_normalize_input_scope(meta$input_scope)
    dat$comparison_dir <- meta$comparison_dir
    dat$benchmark_table <- meta$benchmark_table
    dat
  })
  combined <- .combine_generalist_bind_rows(rows)

  combined$run_json <- NA_character_
  if (!is.null(plan_csv) && !is.na(plan_csv) && file.exists(plan_csv)) {
    plan <- .combine_generalist_read_csv_lower(plan_csv)
    required <- c("strategy", "run_json", "dataset_name", "input_scope")
    missing <- setdiff(required, names(plan))
    if (length(missing)) {
      stop("plan_csv missing column(s): ", paste(missing, collapse = ", "), call. = FALSE)
    }
    plan$strategy <- gsub("_", "-", plan$strategy)
    plan$input_scope <- .combine_generalist_normalize_input_scope(plan$input_scope)
    plan <- unique(plan[required])
    combined <- .combine_generalist_key_join(combined, plan, c("strategy", "dataset_name", "input_scope"))
    combined$run_json <- ifelse(is.na(combined$run_json.y) | combined$run_json.y == "",
                                combined$run_json.x,
                                combined$run_json.y)
    combined$run_json.x <- NULL
    combined$run_json.y <- NULL
  }

  combined$patches_per_full_img <- ifelse(grepl("patch", combined$input_scope, ignore.case = TRUE),
                                          NA_real_,
                                          1)
  if (!is.null(patch_counts_csv) && !is.na(patch_counts_csv) && file.exists(patch_counts_csv)) {
    patch_counts <- .combine_generalist_read_csv_lower(patch_counts_csv)
    if ("input_scope" %in% names(patch_counts)) {
      patch_counts$input_scope <- .combine_generalist_normalize_input_scope(patch_counts$input_scope)
    }
    if (!"patches_per_full_img" %in% names(patch_counts)) {
      required <- c("n_patches", "n_full_imgs")
      missing <- setdiff(required, names(patch_counts))
      if (length(missing)) {
        stop("patch_counts_csv needs patches_per_full_img or n_patches,n_full_imgs", call. = FALSE)
      }
      patch_counts$patches_per_full_img <- patch_counts$n_patches / patch_counts$n_full_imgs
    }
    keep <- intersect(c("dataset_name", "input_scope", "patches_per_full_img", "n_patches", "n_full_imgs"),
                      names(patch_counts))
    patch_counts <- unique(patch_counts[keep])
    combined <- .combine_generalist_key_join(combined, patch_counts, c("dataset_name", "input_scope"))
    combined$patches_per_full_img <- ifelse(is.na(combined$patches_per_full_img.y),
                                            combined$patches_per_full_img.x,
                                            combined$patches_per_full_img.y)
    combined$patches_per_full_img.x <- NULL
    combined$patches_per_full_img.y <- NULL
  }
  combined$patches_per_full_img[is.na(combined$patches_per_full_img)] <- 1

  if ("throughput_inputs_per_s" %in% names(combined)) {
    combined$throughput_full_img_equiv_per_s <- combined$throughput_inputs_per_s / combined$patches_per_full_img
  }
  if ("ms_per_input" %in% names(combined)) {
    combined$ms_per_full_img_equiv <- combined$ms_per_input * combined$patches_per_full_img
  }

  front <- c("strategy", "run_json", "dataset_name", "input_scope", "benchmark_table", "source_file")
  combined <- combined[c(front, setdiff(names(combined), front))]
  if ("batch_size" %in% names(combined)) {
    combined <- combined[order(combined$strategy,
                               combined$dataset_name,
                               combined$input_scope,
                               combined$benchmark_table,
                               combined$batch_size), ]
  } else {
    combined <- combined[order(combined$strategy,
                               combined$dataset_name,
                               combined$input_scope,
                               combined$benchmark_table), ]
  }

  if (!is.null(save_rds) && !is.na(save_rds) && nzchar(save_rds)) {
    saveRDS(combined, save_rds)
  }
  if (!is.null(write_csv) && !is.na(write_csv) && nzchar(write_csv)) {
    write.csv(combined, write_csv, row.names = FALSE, na = "")
  }

  combined
}

root_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images"
b12_dir <- file.path(root_dir, "output", "gen_swp", "compute_benchmarks_latency_calibration_b1_b2")
lat_final_dir <- file.path(root_dir, "output", "gen_swp", "compute_benchmarks_latency_final")
throughput_dir <- file.path(root_dir, "output", "gen_swp", "compute_benchmarks_throughput")
cp_tput_dir <- file.path(root_dir, "compute_benchmarks_oom_sweep")

generalist_latency_df <- combine_generalist_benchmark_csvs(
  root_dir = b12_dir,
  csv_grep = "_latency_sweep*\\.csv$",
  plan_csv = NULL,
  patch_counts_csv = NULL,
  exclude_grep = "(^|[/\\\\])_input_copies([/\\\\]|$)",
  save_rds = NULL,
  write_csv = NULL
  )

cp_throughput_latency_df <- combine_generalist_benchmark_csvs(
  root_dir = throughput_dir,
  csv_grep = "_latency_sweep*\\.csv$",
  plan_csv = NULL,
  patch_counts_csv = NULL,
  exclude_grep = "(^|[/\\\\])_input_copies([/\\\\]|$)",
  save_rds = NULL,
  write_csv = NULL
)

cp_tput_full_latency_df <- combine_generalist_benchmark_csvs(
  root_dir = cp_tput_dir,
  csv_grep = "_throughput_sweep*\\.csv$",
  plan_csv = NULL,
  patch_counts_csv = NULL,
  exclude_grep = "(^|[/\\\\])_input_copies([/\\\\]|$)",
  save_rds = NULL,
  write_csv = NULL
)

generalist_single_image_latency_df <- combine_generalist_benchmark_csvs(
  root_dir = lat_final_dir,
  csv_grep = "single_image_latency_fastest_stable*\\.csv$",
  plan_csv = NULL,
  patch_counts_csv = NULL,
  exclude_grep = "(^|[/\\\\])_input_copies([/\\\\]|$)",
  save_rds = NULL,
  write_csv = NULL
)

add_full_image_equiv_metrics <- function(df,
                                         type = c("generalist", "own_method"),
                                         combined_dataset = "combined",
                                         combined_component_datasets = c("keyence", "chem_screen"),
                                         warn_missing_ratio = TRUE) {
  type <- match.arg(type)

  if (type == "generalist") {
    base_scope <- "full_img"
    patch_scope <- "patches"
  } else if (type == "own_method") {
    base_scope <- "cht"
    patch_scope <- "hspc"
  }

  required_cols <- c(
    "dataset_name",
    "input_scope",
    "n_inputs",
    "wall_time_mean_s",
    "ms_per_input"
  )

  missing_cols <- setdiff(required_cols, names(df))

  if (length(missing_cols)) {
    stop(
      "df is missing required column(s): ",
      paste(missing_cols, collapse = ", "),
      call. = FALSE
    )
  }

  count_tbl <- df |>
    dplyr::filter(.data$input_scope %in% c(base_scope, patch_scope)) |>
    dplyr::group_by(.data$dataset_name, .data$input_scope) |>
    dplyr::summarise(
      n_inputs_scope = median(.data$n_inputs, na.rm = TRUE),
      .groups = "drop"
    ) |>
    tidyr::pivot_wider(
      names_from = .data$input_scope,
      values_from = .data$n_inputs_scope
    )

  if (!base_scope %in% names(count_tbl)) {
    count_tbl[[base_scope]] <- NA_real_
  }

  if (!patch_scope %in% names(count_tbl)) {
    count_tbl[[patch_scope]] <- NA_real_
  }

  # Special rule for own_method:
  # combined CHT count = sum(keyence CHT count + chem_screen CHT count)
  # This avoids requiring a literal combined/combined_cht_*.csv file.
  if (type == "own_method") {
    component_tbl <- count_tbl |>
      dplyr::filter(.data$dataset_name %in% combined_component_datasets)

    combined_base_count <- component_tbl |>
      dplyr::summarise(
        n = sum(.data[[base_scope]], na.rm = TRUE)
      ) |>
      dplyr::pull(.data$n)

    if (!is.finite(combined_base_count) || combined_base_count == 0) {
      combined_base_count <- NA_real_
    }

    if (!combined_dataset %in% count_tbl$dataset_name) {
      count_tbl <- dplyr::bind_rows(
        count_tbl,
        tibble::tibble(
          dataset_name = combined_dataset,
          !!base_scope := combined_base_count,
          !!patch_scope := NA_real_
        )
      )
    } else {
      count_tbl <- count_tbl |>
        dplyr::mutate(
          "{base_scope}" := dplyr::case_when(
            .data$dataset_name == combined_dataset &
              (is.na(.data[[base_scope]]) | .data[[base_scope]] == 0) ~ combined_base_count,
            TRUE ~ .data[[base_scope]]
          )
        )
    }
  }

  ratio_tbl <- count_tbl |>
    dplyr::mutate(
      patch_ratio = .data[[patch_scope]] / .data[[base_scope]]
    ) |>
    dplyr::select(
      .data$dataset_name,
      .data$patch_ratio
    )

  if (warn_missing_ratio) {
    missing_ratio <- ratio_tbl |>
      dplyr::filter(is.na(.data$patch_ratio) | is.infinite(.data$patch_ratio)) |>
      dplyr::pull(.data$dataset_name)

    if (length(missing_ratio)) {
      warning(
        "Could not compute ",
        patch_scope,
        " / ",
        base_scope,
        " ratio for dataset(s): ",
        paste(unique(missing_ratio), collapse = ", "),
        call. = FALSE
      )
    }
  }

  df |>
    dplyr::select(-dplyr::any_of(c(
      "patches_per_full_img",
      "n_full_img_equiv",
      "n_patches_equiv",
      "throughput_full_img_equiv_per_s",
      "ms_per_full_img_equiv",
      "ms_per_input_original",
      "patch_ratio"
    ))) |>
    dplyr::left_join(ratio_tbl, by = "dataset_name") |>
    dplyr::mutate(
      patches_per_full_img = dplyr::case_when(
        .data$input_scope == patch_scope ~ .data$patch_ratio,
        TRUE ~ 1
      ),

      n_full_img_equiv = dplyr::case_when(
        .data$input_scope == patch_scope ~ .data$n_inputs / .data$patch_ratio,
        TRUE ~ .data$n_inputs
      ),

      n_patches_equiv = dplyr::case_when(
        .data$input_scope == patch_scope ~ .data$n_inputs,
        TRUE ~ .data$n_inputs * .data$patch_ratio
      ),

      throughput_full_img_equiv_per_s =
        .data$n_full_img_equiv / .data$wall_time_mean_s,

      ms_per_full_img_equiv =
        1000 * .data$wall_time_mean_s / .data$n_full_img_equiv,

      ms_per_input_original = .data$ms_per_input
    ) |>
    dplyr::select(-.data$patch_ratio)
}
## to find b1-2 right batch sizes
generalist_latency_df_fixed <- add_full_image_equiv_metrics(
  generalist_latency_df,
  type = "generalist"
)
## same for cp
cp_throughput_latency_df_fixed <- add_full_image_equiv_metrics(
  cp_throughput_latency_df,
  type = "generalist"
)

cp_multiimg_throughput_dir <- add_full_image_equiv_metrics(
  cp_tput_full_latency_df,
  type = "generalist"
)

gen_sgl_img_latency_df <- add_full_image_equiv_metrics(
  generalist_single_image_latency_df,
  type = "generalist"
)

## use comparision_dir to distinguish b/w main for latency and throughput for throughput
gen_latency_throughput_dervied_obj <- rbind(cp_multiimg_throughput_dir, gen_sgl_img_latency_df) |>
  # benchmark fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))
save(gen_latency_throughput_dervied_obj, file = "data/gen_latency_throughput_dervied_obj.rda")


