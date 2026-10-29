source(file.path(getwd(), "/inst/data-raw/combine_generalist_compute_sweeps.R"))
library(tidyverse)

.normalize_own_names <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("(^_+|_+$)", "", x)
}

.normalize_own_path <- function(path, must_work = TRUE) {
  normalizePath(
    path.expand(path),
    winslash = "/",
    mustWork = must_work
  )
}

.read_own_csv_lower <- function(path) {
  dat <- readr::read_csv(
    path,
    show_col_types = FALSE
  )

  names(dat) <- .normalize_own_names(names(dat))
  dat
}

.infer_own_dataset_from_directories <- function(
    path,
    datasets = c("keyence", "chem_screen", "combined")) {

  path_parts <- strsplit(
    dirname(path),
    "/",
    fixed = TRUE
  )[[1]]

  matches <- path_parts[path_parts %in% datasets]

  if (!length(matches)) {
    return(NA_character_)
  }

  # Use the deepest matching dataset directory.
  tail(matches, 1)
}

.canonicalize_own_input_scope <- function(x) {
  x <- .normalize_own_names(as.character(x))

  dplyr::case_when(
    x %in% c("cht", "full_img") ~ "cht",
    x %in% c("prep", "cht_crop") ~ "prep",
    x %in% c("hspc", "patch") ~ "hspc",
    TRUE ~ x
  )
}

.infer_own_metadata_from_path <- function(
    csv_file,
    larger_root_dir,
    datasets = c("keyence", "chem_screen", "combined"),
    input_scopes = c("cht", "hspc", "prep")) {

  full <- .normalize_own_path(
    csv_file,
    must_work = TRUE
  )

  root <- .normalize_own_path(
    larger_root_dir,
    must_work = TRUE
  )

  rel <- full

  if (startsWith(rel, root)) {
    rel <- substring(rel, nchar(root) + 1L)
    rel <- sub("^[/\\\\]+", "", rel)
  }

  rel_parts <- strsplit(
    gsub("\\\\+", "/", rel),
    "/",
    fixed = FALSE
  )[[1]]

  file_stem <- tools::file_path_sans_ext(
    basename(full)
  )

  dataset_from_dir <- if (
    length(rel_parts) >= 2L &&
    rel_parts[[1]] %in% datasets
  ) {
    rel_parts[[1]]
  } else {
    NA_character_
  }

  dataset_from_file <- NA_character_
  input_scope_from_file <- NA_character_

  datasets_ordered <- datasets[
    order(nchar(datasets), decreasing = TRUE)
  ]

  for (ds in datasets_ordered) {
    prefix <- paste0(ds, "_")

    if (startsWith(file_stem, prefix)) {
      dataset_from_file <- ds

      remainder <- substring(
        file_stem,
        nchar(prefix) + 1L
      )

      for (scope in input_scopes) {
        scope_pattern <- paste0(
          "^",
          scope,
          "($|_|\\.)"
        )

        if (grepl(scope_pattern, remainder)) {
          input_scope_from_file <- scope
          break
        }
      }

      break
    }
  }

  tibble::tibble(
    source_file = full,
    dataset_name = dplyr::coalesce(
      dataset_from_dir,
      dataset_from_file
    ),
    input_scope = input_scope_from_file,
    output_table = file_stem
  )
}

.resolve_own_csv_dirs <- function(
    csv_dirs,
    larger_root_dir) {

  search_dirs <- unlist(
    csv_dirs,
    recursive = TRUE,
    use.names = FALSE
  )

  search_dirs <- search_dirs[
    !is.na(search_dirs) &
      nzchar(search_dirs)
  ]

  if (!length(search_dirs)) {
    stop(
      "csv_dirs was supplied but contained no directories.",
      call. = FALSE
    )
  }

  search_dirs <- path.expand(search_dirs)

  # On the Linux cluster, paths not beginning with "/" are
  # interpreted relative to larger_root_dir.
  relative_dirs <- !startsWith(search_dirs, "/")

  search_dirs[relative_dirs] <- file.path(
    larger_root_dir,
    search_dirs[relative_dirs]
  )

  missing_dirs <- !dir.exists(search_dirs)

  if (any(missing_dirs)) {
    stop(
      "The following CSV directories do not exist:\n",
      paste(
        search_dirs[missing_dirs],
        collapse = "\n"
      ),
      call. = FALSE
    )
  }

  search_dirs <- vapply(
    search_dirs,
    .normalize_own_path,
    character(1),
    must_work = TRUE
  )

  unique(search_dirs)
}

combine_own_method_output_csvs <- function(
    larger_root_dir,
    csv_dirs = NULL,
    datasets = c("keyence", "chem_screen", "combined"),
    input_scopes = c("cht", "hspc", "prep"),
    strategy = "own_method",
    prep_stage_keep = "cht_crop_rotate_patch",
    csv_grep = "\\.csv$") {

  larger_root_dir <- .normalize_own_path(
    larger_root_dir,
    must_work = TRUE
  )

  if (is.null(csv_dirs)) {
    # Original behavior:
    # search the complete root and infer dataset/scope from
    # the directory and filename convention.
    csv_files <- list.files(
      larger_root_dir,
      pattern = csv_grep,
      recursive = TRUE,
      full.names = TRUE
    )

    if (!length(csv_files)) {
      stop(
        "No CSV files found under: ",
        larger_root_dir,
        call. = FALSE
      )
    }

    metadata_tbl <- purrr::map_dfr(
      csv_files,
      .infer_own_metadata_from_path,
      larger_root_dir = larger_root_dir,
      datasets = datasets,
      input_scopes = input_scopes
    )
  } else {
    # Explicit-directory behavior:
    # filenames only need to match csv_grep.
    search_dirs <- .resolve_own_csv_dirs(
      csv_dirs = csv_dirs,
      larger_root_dir = larger_root_dir
    )

    csv_files <- search_dirs |>
      purrr::map(
        \(directory) {
          list.files(
            directory,
            pattern = csv_grep,
            recursive = TRUE,
            full.names = TRUE
          )
        }
      ) |>
      unlist(use.names = FALSE) |>
      unique()

    if (!length(csv_files)) {
      stop(
        "No files matching '",
        csv_grep,
        "' were found under:\n",
        paste(search_dirs, collapse = "\n"),
        call. = FALSE
      )
    }

    csv_files <- vapply(
      csv_files,
      .normalize_own_path,
      character(1),
      must_work = TRUE
    )

    metadata_tbl <- tibble::tibble(
      source_file = csv_files,

      # Find keyence, chem_screen, or combined anywhere among
      # the file's parent directories.
      dataset_name = vapply(
        csv_files,
        .infer_own_dataset_from_directories,
        character(1),
        datasets = datasets
      ),

      # Read this from the CSV later.
      input_scope = NA_character_,

      output_table = tools::file_path_sans_ext(
        basename(csv_files)
      )
    )
  }

  metadata_tbl <- metadata_tbl |>
    dplyr::filter(
      .data$dataset_name %in% datasets,
      is.na(.data$input_scope) |
        .data$input_scope %in% input_scopes
    )

  if (!nrow(metadata_tbl)) {
    stop(
      "No CSVs matched the requested datasets and input scopes.",
      call. = FALSE
    )
  }

  rows <- lapply(
    seq_len(nrow(metadata_tbl)),
    function(i) {
      meta <- metadata_tbl[i, ]

      source_file <- meta$source_file[[1]]
      dataset_name <- meta$dataset_name[[1]]
      input_scope_from_path <- meta$input_scope[[1]]
      output_table <- meta$output_table[[1]]

      dat <- .read_own_csv_lower(source_file)

      if (
        is.na(input_scope_from_path) ||
        !nzchar(input_scope_from_path)
      ) {
        # Explicit-directory mode: input_scope must already
        # exist inside the CSV.
        if (!"input_scope" %in% names(dat)) {
          warning(
            "Skipping CSV because it has no input_scope column: ",
            source_file,
            call. = FALSE
          )

          return(NULL)
        }

        dat <- dat |>
          dplyr::mutate(
            input_scope = .canonicalize_own_input_scope(
              .data$input_scope
            )
          )
        } else {
        # Original inference mode.
        dat <- dat |>
          dplyr::mutate(
            input_scope = input_scope_from_path
          )
      }

      dat <- dat |>
        dplyr::filter(
          .data$input_scope %in% input_scopes
        )

      if (!nrow(dat)) {
        warning(
          "Skipping CSV because it contained no requested ",
          "input_scope values: ",
          source_file,
          call. = FALSE
        )

        return(NULL)
      }

      # Apply the stage filter only to prep rows.
      if (any(dat$input_scope == "prep", na.rm = TRUE)) {
        if (!"stage" %in% names(dat)) {
          warning(
            "Removing prep rows because the CSV has no ",
            "stage column: ",
            source_file,
            call. = FALSE
          )

          dat <- dat |>
            dplyr::filter(
              .data$input_scope != "prep"
            )
        } else {
          dat <- dat |>
            dplyr::filter(
              .data$input_scope != "prep" |
                .data$stage == prep_stage_keep
            )
        }
      }

      if (!nrow(dat)) {
        warning(
          "Skipping CSV because no rows remained after ",
          "prep-stage filtering: ",
          source_file,
          call. = FALSE
        )

        return(NULL)
      }

      dat <- dat |>
        dplyr::mutate(
          strategy = .env$strategy,
          dataset_name = dataset_name,
          output_table = output_table,
          source_file = source_file
        )

      front <- c(
        "strategy",
        "dataset_name",
        "input_scope",
        "output_table",
        "source_file"
      )

      dat |>
        dplyr::select(
          dplyr::all_of(front),
          dplyr::everything()
        )
    }
  )

  combined <- dplyr::bind_rows(rows)

  if (!nrow(combined)) {
    stop(
      "CSV files were found, but no rows remained after filtering.",
      call. = FALSE
    )
  }

  combined |>
    dplyr::arrange(
      .data$dataset_name,
      .data$input_scope,
      .data$output_table
    )
}

larger_root_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/unet_batch_size/b_12_probe"

raw_own_method_compute_df <- combine_own_method_output_csvs(
  larger_root_dir = larger_root_dir
)

init_own_method_latency_df <- add_full_image_equiv_metrics(
  raw_own_method_compute_df,
  type = "own_method"
)

best_runs_full <- init_own_method_latency_df |>
  filter(input_scope != "prep") |>
  group_by(dataset_name, input_scope) |>
  slice_min(ms_per_full_img_equiv, n=1)

cht_batches <- best_runs_full |>
  filter(input_scope == "cht") |>
  transmute(
    cht_source = dataset_name,
    CHT_BATCH_SIZE = as.integer(batch_size)
  )

batch_config <- best_runs_full |>
  filter(input_scope == "hspc") |>
  transmute(
    SPLIT = dataset_name,
    HSPC_BATCH_SIZE = as.integer(batch_size),
    cht_source = if_else(   # combined uses the keyence CHT batch size.
      SPLIT == "combined",
      "keyence",
      SPLIT
    )
  ) %>%
  left_join(cht_batches, by = "cht_source") %>%
  select(
    SPLIT,
    CHT_BATCH_SIZE,
    HSPC_BATCH_SIZE
  ) %>%
  arrange(match(SPLIT, c("combined", "keyence", "chem_screen")))

write.csv(
  batch_config,
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/own_method_found_batch_sizes.csv",
  row.names = FALSE,
  quote = FALSE
)

third_chem_screen_hspc <- init_own_method_latency_df |>
  filter(
    dataset_name == "chem_screen",
    input_scope == "hspc",
    is.finite(ms_per_full_img_equiv),
    !is.na(batch_size)
  ) |>
  # Ensure each batch size is represented only once.
  group_by(batch_size) |>
  slice_min(
    ms_per_full_img_equiv,
    n = 1,
    with_ties = FALSE
  ) |>
  ungroup() |>
  arrange(
    ms_per_full_img_equiv,
    batch_size
  ) |>
  slice(3)

batch_config_third_chem <- batch_config |>
  mutate(
    HSPC_BATCH_SIZE = if_else(
      SPLIT == "chem_screen",
      as.integer(third_chem_screen_hspc$batch_size[[1]]),
      HSPC_BATCH_SIZE
    )
  ) |>
  filter(SPLIT == "chem_screen") |>
  mutate(CHT_BATCH_SIZE = CHT_BATCH_SIZE - 1)

readr::write_csv(
  batch_config_third_chem,
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/own_method_found_batch_sizes_second_chem_hspc.csv",
)

new_base <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/inference/own_methods"
l_base <- file.path(new_base, "upd_pipeline_latency_cv2_roi_local")
tp_base <- file.path(new_base, "upd_pipeline_throughput_cv2_roi_local")
new_own_method_dirs <- c(
  file.path(l_base, "keyence", "source_b1_patch_b16_cv2_roi_local"),
  file.path(l_base, "chem_screen", "source_b1_patch_b16_cv2_roi_local"),
  file.path(l_base, "combined", "source_b1_patch_b16_cv2_roi_local"),
  file.path(tp_base, "keyence", "cht_b6_hspc_b98_cv2_roi_local"),
  file.path(tp_base, "chem_screen", "cht_b6_hspc_b224_cv2_roi_local"),
  file.path(tp_base, "combined", "cht_b6_hspc_b32_cv2_roi_local")

)
rj <- combine_own_method_output_csvs(
  larger_root_dir = larger_root_dir,
  csv_dirs = new_own_method_dirs,
  csv_grep = "cv2_roi_local\\.csv$"
)
own_method_latency_df <- add_full_image_equiv_metrics(
  rj,
  type = "own_method"
) |>
  # benchmark fields this object's runs never populate
  select(where(\(x) !all(is.na(x))))
save(own_method_latency_df, file = "data/own_method_latency_df.rda")
