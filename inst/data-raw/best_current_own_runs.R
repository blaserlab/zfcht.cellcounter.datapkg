# best_current_own_runs: own_method per-image validation metrics, restricted
# to each dataset's best-performing training run.
#
# Derived from R/globals.R (own_hspc_validation_all -> best_json_path_per_dataset
# -> best_current_own_runs) in the zf_im analysis repo. Centralized here
# because best_current_own_runs is consumed by >1 downstream object in this
# package (plot_metrics_tbl, own_met_summary) -- see
# inst/data-raw/plot_metrics_tbl.R and inst/data-raw/gpu_cost_summaries.R.
#
# Note: best_json_path_per_dataset itself is *not* exported separately. It
# remains independently computed in the zf_im repo's R/globals.R, where it is
# also consumed directly by sup_gpu_train_compute.R; recomputing it here (and
# again in gpu_cost_summaries.R) is cheap and deterministic from
# own_hspc_validation_all.
library(dplyr)

load("data/own_hspc_validation_all.rda")

best_json_path_per_dataset <- own_hspc_validation_all |>
  filter(inst_seg_type == "fps") |>
  filter(abs(threshold - 0.5) < 1e-3) |>
  mutate(
    recall = if_else(tp + fn == 0, 0, tp / (tp + fn)),
    precision = if_else(tp + fp == 0, 0, tp / (tp + fp)),
    f1 = if_else(precision + recall == 0, 0, 2 * precision * recall / (precision + recall)),
    ap = if_else(tp + fp + fn == 0, 0, tp / (tp + fp + fn))
  ) |>
  group_by(dataset, best_json_path) |>
  summarise(mean_f1 = mean(f1, na.rm = TRUE), .groups = "drop") |>
  group_by(dataset) |>
  slice_max(order_by = mean_f1, n = 1, with_ties = FALSE) |>
  ungroup() |>
  pull(best_json_path) |>
  as.list()

best_current_own_runs <- own_hspc_validation_all |>
  filter(
    inst_seg_type == "fps" &
      abs(threshold - 0.5) < 1e-3 &
      best_json_path %in% best_json_path_per_dataset
  ) |>
  mutate(
    method = "own_method",
    count = tp + fn,
    recall = if_else(tp + fn == 0, 0, tp / (tp + fn)),
    precision = if_else(tp + fp == 0, 0, tp / (tp + fp)),
    f1 = if_else(precision + recall == 0, 0, 2 * precision * recall / (precision + recall)),
    ap = if_else(tp + fp + fn == 0, 0, tp / (tp + fp + fn))
  )

dir.create("data", showWarnings = FALSE)
save(best_current_own_runs, file = "data/best_current_own_runs.rda")
