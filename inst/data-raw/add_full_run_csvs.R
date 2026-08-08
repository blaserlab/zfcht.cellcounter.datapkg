library(tidyverse)

# -------------------------------------------------------------------------
# Configuration
# -------------------------------------------------------------------------

metric <- "f1"

bsdirr <- path.expand(
  "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/inference/own_methods/full_pipeline"
)

updated_results_dir <- file.path(
  bsdirr,
  "upd_cv2_roi_local"
)

legacy_date <- "06052026"
new_legacy_date <- "07172026"
upd_cv2_date <- "08082026"

splits <- c(
  "keyence",
  "chem_screen",
  "combined"
)

# -------------------------------------------------------------------------
# Add common columns and recalculate F1 consistently
# -------------------------------------------------------------------------

add_metric_columns <- function(df, split) {
  df |>
    mutate(
      variant = "own_method",
      method = "own_method",
      dataset = split,
      f1 = if_else(
        2 * tp + fp + fn > 0,
        2 * tp / (2 * tp + fp + fn),
        NA_real_
      )
    )
}

# -------------------------------------------------------------------------
# Read original legacy results
# -------------------------------------------------------------------------

read_legacy_results <- function(
    base_dir,
    split,
    mmddyyyy
) {
  csv_file <- file.path(
    base_dir,
    split,
    "stitched",
    paste0(
      "keyence_interagreement_seg_gt_vs_inst_pred_",
      mmddyyyy,
      ".csv"
    )
  )

  if (!file.exists(csv_file)) {
    stop(
      "Original results file does not exist:\n",
      csv_file
    )
  }

  read_csv(
    csv_file,
    show_col_types = FALSE
  ) |>
    add_metric_columns(split = split)
}

# -------------------------------------------------------------------------
# Find and read a new results file
# -------------------------------------------------------------------------

read_updated_results <- function(
    base_dir,
    split,
    mmddyyyy
) {
  stitched_dir <- file.path(
    base_dir,
    split,
    "stitched"
  )

  if (!dir.exists(stitched_dir)) {
    stop(
      "Stitched directory does not exist:\n",
      stitched_dir
    )
  }

  file_pattern <- paste0(
    "^",
    split,
    ".*interagreement_seg_gt_vs_inst_pred.*",
    mmddyyyy,
    "\\.csv$"
  )

  matching_files <- list.files(
    path = stitched_dir,
    pattern = file_pattern,
    full.names = TRUE,
    ignore.case = TRUE
  )

  if (length(matching_files) != 1) {
    stop(
      "Expected exactly one matching CSV for split '",
      split,
      "' in:\n",
      stitched_dir,
      "\nPattern: ",
      file_pattern,
      "\nFound ",
      length(matching_files),
      " matching files.",
      if (length(matching_files) > 0) {
        paste0(
          "\nMatching files:\n",
          paste(
            basename(matching_files),
            collapse = "\n"
          )
        )
      } else {
        ""
      }
    )
  }

  read_csv(
    matching_files[[1]],
    show_col_types = FALSE
  ) |>
    add_metric_columns(split = split)
}

# -------------------------------------------------------------------------
# Read original results
# -------------------------------------------------------------------------

full_pipeline_validation_inst_metrics <- map_dfr(
  splits,
  \(split) {
    read_legacy_results(
      base_dir = bsdirr,
      split = split,
      mmddyyyy = legacy_date
    )
  }
) |>
  filter(root_name != "summary")

# -------------------------------------------------------------------------
# Read new legacy results
# -------------------------------------------------------------------------

new_legacy_inst_metrics <- map_dfr(
  splits,
  \(split) {
    read_updated_results(
      base_dir = updated_results_dir,
      split = split,
      mmddyyyy = new_legacy_date
    )
  }
) |>
  filter(root_name != "summary")

# -------------------------------------------------------------------------
# Read CV2 ROI-local results
# -------------------------------------------------------------------------

new_cv2_inst_metrics <- map_dfr(
  splits,
  \(split) {
    read_updated_results(
      base_dir = updated_results_dir,
      split = split,
      mmddyyyy = upd_cv2_date
    )
  }
) |>
  filter(root_name != "summary")

# -------------------------------------------------------------------------
# Confirm that the requested metric exists
# -------------------------------------------------------------------------

metric_tables <- list(
  original = full_pipeline_validation_inst_metrics,
  new_legacy = new_legacy_inst_metrics,
  cv2_roi_local = new_cv2_inst_metrics
)

missing_metric_tables <- names(metric_tables)[
  !map_lgl(
    metric_tables,
    \(df) metric %in% names(df)
  )
]

if (length(missing_metric_tables) > 0) {
  stop(
    "Metric '",
    metric,
    "' is missing from: ",
    paste(
      missing_metric_tables,
      collapse = ", "
    )
  )
}

original_metrics <- full_pipeline_validation_inst_metrics |>
  transmute(
    dataset,
    root_name,
    original_value = .data[[metric]]
  )

new_metrics <- bind_rows(
  new_legacy_inst_metrics |>
    transmute(
      dataset,
      root_name,
      implementation = "New legacy",
      new_value = .data[[metric]]
    ),
  new_cv2_inst_metrics |>
    transmute(
      dataset,
      root_name,
      implementation = "CV2 ROI-local",
      new_value = .data[[metric]]
    )
)
full_pipeline_validation_inst_metrics <- new_metrics |>
  filter(implementation == "CV2 ROI-local")
save(
  full_pipeline_validation_inst_metrics,
  file = path.expand(
    "~/xavier_workspace/zfcht.cellcounter.datapkg/data/full_pipeline_validation_inst_metrics.rda"
  )
)
