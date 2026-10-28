# cellpose_sam_res / stardist_res / ms_sam_res: best-parameter-combo summaries
# (per summarise_and_get_best_run_df()) for each generalist model's parameter
# sweep.
#
# Derived from R/global_objects.R (summarise_and_get_best_run_df() and its
# three call sites) in the zf_im analysis repo, which has since been updated
# to consume these three objects directly instead of recomputing them.
#
# NOTE: cellpose_inf / stardist_inf / microsam_inf (the raw per-run tables
# this script loads below) were retired from data/ once this script's outputs
# were confirmed to reproduce the analysis repo's prior computation exactly
# and nothing else referenced the raw tables directly. This script is
# therefore no longer re-runnable as-is -- it is kept for provenance/
# documentation of how cellpose_sam_res/stardist_res/ms_sam_res were derived.
# To regenerate from scratch, first rebuild cellpose_inf/stardist_inf/
# microsam_inf via inst/data-raw/load_inference.R (which itself reads from
# CSVs on network storage -- not guaranteed to still be reachable/unchanged).
library(dplyr)

summarise_and_get_best_run_df <- function(
    df,
    run_cols,
    threshold_value = 0.5,
    threshold_tol = 1e-3,
    metric_to_rank = "mean_f1"
) {
  stopifnot(is.character(run_cols))

  missing_cols <- setdiff(c("file", "threshold", "tp", "fp", "fn", run_cols), names(df))

  if (length(missing_cols) > 0) {
    stop(
      "Missing required columns: ",
      paste(missing_cols, collapse = ", ")
    )
  }

  df_thresh <- df |>
    filter(abs(threshold - threshold_value) < threshold_tol)

  summary_df <- df_thresh |>
    group_by(file, across(all_of(run_cols))) |>
    summarise(
      tp = sum(tp, na.rm = TRUE),
      fp = sum(fp, na.rm = TRUE),
      fn = sum(fn, na.rm = TRUE),

      tp_in_cht = if ("tp_in_cht" %in% names(df_thresh)) sum(tp_in_cht, na.rm = TRUE) else NA_real_,
      fp_in_cht = if ("fp_in_cht" %in% names(df_thresh)) sum(fp_in_cht, na.rm = TRUE) else NA_real_,
      fn_in_cht = if ("fn_in_cht" %in% names(df_thresh)) sum(fn_in_cht, na.rm = TRUE) else NA_real_,

      tp_out_cht = if ("tp_out_cht" %in% names(df_thresh)) sum(tp_out_cht, na.rm = TRUE) else NA_real_,
      fp_out_cht = if ("fp_out_cht" %in% names(df_thresh)) sum(fp_out_cht, na.rm = TRUE) else NA_real_,
      fn_out_cht = if ("fn_out_cht" %in% names(df_thresh)) sum(fn_out_cht, na.rm = TRUE) else NA_real_,

      ap = if ("ap" %in% names(df_thresh)) mean(ap, na.rm = TRUE) else NA_real_,
      ap_in_cht = if ("ap_in_cht" %in% names(df_thresh)) mean(ap_in_cht, na.rm = TRUE) else NA_real_,
      ap_out_cht = if ("ap_out_cht" %in% names(df_thresh)) mean(ap_out_cht, na.rm = TRUE) else NA_real_,

      .groups = "drop"
    ) |>
    mutate(
      precision = if_else(tp + fp == 0, 0, tp / (tp + fp)),
      recall = if_else(tp + fn == 0, 0, tp / (tp + fn)),
      f1 = if_else(
        precision + recall == 0,
        0,
        2 * precision * recall / (precision + recall)
      ),

      precision_in_cht = if_else(
        is.na(tp_in_cht + fp_in_cht) | tp_in_cht + fp_in_cht == 0,
        0,
        tp_in_cht / (tp_in_cht + fp_in_cht)
      ),
      recall_in_cht = if_else(
        is.na(tp_in_cht + fn_in_cht) | tp_in_cht + fn_in_cht == 0,
        0,
        tp_in_cht / (tp_in_cht + fn_in_cht)
      ),
      f1_in_cht = if_else(
        precision_in_cht + recall_in_cht == 0,
        0,
        2 * precision_in_cht * recall_in_cht / (precision_in_cht + recall_in_cht)
      ),

      precision_out_cht = if_else(
        is.na(tp_out_cht + fp_out_cht) | tp_out_cht + fp_out_cht == 0,
        0,
        tp_out_cht / (tp_out_cht + fp_out_cht)
      ),
      recall_out_cht = if_else(
        is.na(tp_out_cht + fn_out_cht) | tp_out_cht + fn_out_cht == 0,
        0,
        tp_out_cht / (tp_out_cht + fn_out_cht)
      ),
      f1_out_cht = if_else(
        precision_out_cht + recall_out_cht == 0,
        0,
        2 * precision_out_cht * recall_out_cht / (precision_out_cht + recall_out_cht)
      )
    ) |>
    group_by(across(all_of(run_cols))) |>
    summarise(
      mean_tp = mean(tp, na.rm = TRUE),
      mean_fp = mean(fp, na.rm = TRUE),
      mean_fn = mean(fn, na.rm = TRUE),

      mean_tp_in_cht = mean(tp_in_cht, na.rm = TRUE),
      mean_fp_in_cht = mean(fp_in_cht, na.rm = TRUE),
      mean_fn_in_cht = mean(fn_in_cht, na.rm = TRUE),

      mean_tp_out_cht = mean(tp_out_cht, na.rm = TRUE),
      mean_fp_out_cht = mean(fp_out_cht, na.rm = TRUE),
      mean_fn_out_cht = mean(fn_out_cht, na.rm = TRUE),

      mean_precision = mean(precision, na.rm = TRUE),
      mean_recall = mean(recall, na.rm = TRUE),
      mean_f1 = mean(f1, na.rm = TRUE),
      mean_ap = mean(ap, na.rm = TRUE),

      mean_precision_in_cht = mean(precision_in_cht, na.rm = TRUE),
      mean_recall_in_cht = mean(recall_in_cht, na.rm = TRUE),
      mean_f1_in_cht = mean(f1_in_cht, na.rm = TRUE),
      mean_ap_in_cht = mean(ap_in_cht, na.rm = TRUE),

      mean_precision_out_cht = mean(precision_out_cht, na.rm = TRUE),
      mean_recall_out_cht = mean(recall_out_cht, na.rm = TRUE),
      mean_f1_out_cht = mean(f1_out_cht, na.rm = TRUE),
      mean_ap_out_cht = mean(ap_out_cht, na.rm = TRUE),

      n_files = n(),
      .groups = "drop"
    )

  if (!metric_to_rank %in% names(summary_df)) {
    stop("metric_to_rank not found in summary_df: ", metric_to_rank)
  }

  best_run <- summary_df |>
    group_by(dataset) |>
    slice_max(
      order_by = .data[[metric_to_rank]],
      n = 1,
      with_ties = FALSE
    ) |>
    ungroup()

  best_run_df <- df_thresh |>
    semi_join(
      best_run |> select(all_of(run_cols)),
      by = run_cols
    )

  list(
    summary_df = summary_df,
    best_run = best_run,
    best_run_df = best_run_df
  )
}

load("data/cellpose_inf.rda")
load("data/stardist_inf.rda")
load("data/microsam_inf.rda")

cellpose_sam_res <- summarise_and_get_best_run_df(
  cellpose_inf,
  run_cols = c(
    "diameter",
    "rel_scale",
    "flow_threshold",
    "cellprob_threshold",
    "niter",
    "dataset"
  )
)

stardist_res <- summarise_and_get_best_run_df(
  stardist_inf,
  run_cols = c(
    "pretrained_model",
    "normalize_low",
    "normalize_high",
    "rel_scale",
    "stardist_base_scale",
    "effective_scale",
    "nms_thresh",
    "prob_thresh",
    "stardist_avg_diameter",
    "estimated_dataset_diameter",
    "crop_to_cht_bbox",
    "cht_bbox_halo",
    "dataset"
  )
)

ms_sam_res <- summarise_and_get_best_run_df(
  microsam_inf,
  run_cols = c(
    "rel_scale",
    "tile_shape",
    "halo",
    "mode",
    "center_distance_threshold",
    "boundary_distance_threshold",
    "foreground_threshold",
    "distance_smoothing",
    "foreground_smoothing",
    "dataset"
  )
)

dir.create("data", showWarnings = FALSE)
save(cellpose_sam_res, file = "data/cellpose_sam_res.rda")
save(stardist_res, file = "data/stardist_res.rda")
save(ms_sam_res, file = "data/ms_sam_res.rda")
