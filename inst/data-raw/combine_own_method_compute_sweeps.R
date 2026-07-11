library(tidyverse)

.normalize_own_names <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("(^_+|_+$)", "", x)
}

.normalize_own_path <- function(path, must_work = TRUE) {
  normalizePath(path.expand(path), winslash = "/", mustWork = must_work)
}

.read_own_csv_lower <- function(path) {
  dat <- readr::read_csv(path, show_col_types = FALSE)
  names(dat) <- .normalize_own_names(names(dat))
  dat
}

.infer_own_metadata_from_path <- function(csv_file,
                                          larger_root_dir,
                                          datasets = c("keyence", "chem_screen", "combined"),
                                          input_scopes = c("cht", "hspc", "prep")) {

  full <- .normalize_own_path(csv_file, must_work = TRUE)
  root <- .normalize_own_path(larger_root_dir, must_work = TRUE)

  rel <- full
  if (startsWith(rel, root)) {
    rel <- substring(rel, nchar(root) + 1L)
    rel <- sub("^[/\\\\]+", "", rel)
  }

  rel_parts <- strsplit(gsub("\\\\+", "/", rel), "/", fixed = FALSE)[[1]]
  file_stem <- tools::file_path_sans_ext(basename(full))

  dataset_from_dir <- if (length(rel_parts) >= 2 && rel_parts[[1]] %in% datasets) {
    rel_parts[[1]]
  } else {
    NA_character_
  }

  dataset_from_file <- NA_character_
  input_scope_from_file <- NA_character_

  datasets_ordered <- datasets[order(nchar(datasets), decreasing = TRUE)]

  for (ds in datasets_ordered) {
    prefix <- paste0(ds, "_")

    if (startsWith(file_stem, prefix)) {
      dataset_from_file <- ds
      remainder <- substring(file_stem, nchar(prefix) + 1L)

      for (scope in input_scopes) {
        if (grepl(paste0("^", scope, "($|_|\\.)"), remainder)) {
          input_scope_from_file <- scope
          break
        }
      }

      break
    }
  }

  tibble(
    source_file = full,
    dataset_name = dplyr::coalesce(dataset_from_dir, dataset_from_file),
    input_scope = input_scope_from_file,
    output_table = file_stem
  )
}

combine_own_method_output_csvs <- function(larger_root_dir,
                                           datasets = c("keyence", "chem_screen", "combined"),
                                           input_scopes = c("cht", "hspc", "prep"),
                                           strategy = "own_method",
                                           prep_stage_keep = "cht_crop_rotate_patch",
                                           csv_grep = "\\.csv$") {

  larger_root_dir <- .normalize_own_path(larger_root_dir, must_work = TRUE)

  csv_files <- list.files(
    larger_root_dir,
    pattern = csv_grep,
    recursive = TRUE,
    full.names = TRUE
  )

  if (!length(csv_files)) {
    stop("No CSV files found under: ", larger_root_dir, call. = FALSE)
  }

  metadata_tbl <- purrr::map_dfr(
    csv_files,
    .infer_own_metadata_from_path,
    larger_root_dir = larger_root_dir,
    datasets = datasets,
    input_scopes = input_scopes
  ) |>
    filter(
      dataset_name %in% datasets,
      input_scope %in% input_scopes
    )

  if (!nrow(metadata_tbl)) {
    stop(
      "No CSVs matched the expected pattern: ",
      "<larger_root_dir>/<dataset>/<dataset>_<input_scope>*.csv",
      call. = FALSE
    )
  }

  rows <- lapply(seq_len(nrow(metadata_tbl)), function(i) {
    meta <- metadata_tbl[i, ]

    dat <- .read_own_csv_lower(meta$source_file)

    if (identical(meta$input_scope, "prep")) {
      if (!"stage" %in% names(dat)) {
        warning(
          "Skipping prep CSV because it has no stage column: ",
          meta$source_file,
          call. = FALSE
        )
        return(NULL)
      }

      dat <- dat |>
        filter(.data$stage == prep_stage_keep)

      if (!nrow(dat)) {
        warning(
          "Skipping prep CSV because no rows had stage == '",
          prep_stage_keep,
          "': ",
          meta$source_file,
          call. = FALSE
        )
        return(NULL)
      }
    }

    dat <- dat |>
      mutate(
        strategy = strategy,
        dataset_name = meta$dataset_name,
        input_scope = meta$input_scope,
        output_table = meta$output_table,
        source_file = meta$source_file
      )

    front <- c(
      "strategy",
      "dataset_name",
      "input_scope",
      "output_table",
      "source_file"
    )

    dat |>
      select(all_of(front), everything())
  })

  combined <- bind_rows(rows)

  if (!nrow(combined)) {
    stop("CSV files were found, but no rows remained after filtering.", call. = FALSE)
  }

  combined |>
    arrange(
      .data$dataset_name,
      .data$input_scope,
      .data$output_table
    )
}

larger_root_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep/unet_batch_size/b_12_probe"

raw_own_method_compute_df <- combine_own_method_output_csvs(
  larger_root_dir = larger_root_dir
)
own_method_latency_df <- add_full_image_equiv_metrics(
  raw_own_method_compute_df,
  type = "own_method"
)
save(own_method_latency_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/own_method_latency_df.rda")

