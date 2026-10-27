# met_summary_gen_swp / own_met_summary: mean-F1 x GPU-cost summaries for
# generalist models and the own_method pipeline, used by
# gpu_combined_cost_barplot.R's hspc_cost_summary.
#
# Derived from R/global_objects.R in the zf_im analysis repo.
library(dplyr)

load("data/own_hspc_validation_all.rda")
load("data/own_hspc_runtime_all.rda")
load("data/gen_comp_pw_full_img_rt_df.rda")
load("data/gen_comp_pw_full_img_met_df.rda")
load("data/best_current_own_runs.rda")

# best_json_path_per_dataset is also computed independently in the zf_im
# analysis repo's R/globals.R (and again in best_current_own_runs.R in this
# package) -- recomputed here rather than shared since it's cheap and
# deterministic from own_hspc_validation_all.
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

rt_summary_gen_swp <- gen_comp_pw_full_img_rt_df |>
  group_by(method, variant, dataset) |>
  summarise(
    total_epoch_seconds = sum(epoch_seconds, na.rm = TRUE),
    gpu_gb_seconds = sum(gpu_vram_peak_gb * epoch_seconds, na.rm = TRUE),
    gpu_gb_hours = gpu_gb_seconds / 3600,
    mean_gpu_vram_gb_weighted = gpu_gb_seconds / total_epoch_seconds,
    mean_train_param = mean(trainable_parameters, na.rm = TRUE),
    .groups = "drop"
  )

met_summary_gen_swp <- gen_comp_pw_full_img_met_df |>
  filter(method != "interhuman") |>
  group_by(method, variant, dataset) |>
  summarise(mean_f1 = mean(f1, na.rm = TRUE), .groups = "drop") |>
  left_join(rt_summary_gen_swp, by = c("method", "variant", "dataset"))

best_own_model_rt <- own_hspc_runtime_all |>
  filter(best_json_path %in% best_json_path_per_dataset) |>
  mutate(method = "own_method") |>
  group_by(method, variant, dataset) |>
  summarise(
    total_epoch_seconds = sum(epoch_seconds, na.rm = TRUE),
    gpu_gb_seconds = sum(gpu_vram_peak_gb * epoch_seconds, na.rm = TRUE),
    gpu_gb_hours = gpu_gb_seconds / 3600,
    mean_gpu_vram_gb_weighted = gpu_gb_seconds / total_epoch_seconds,
    mean_train_param = mean(trainable_parameters, na.rm = TRUE),
    .groups = "drop"
  )

own_met_summary <- best_current_own_runs |>
  mutate(method = "own_method") |>
  filter(method != "interhuman") |>
  group_by(method, variant, dataset) |>
  summarise(mean_f1 = mean(f1, na.rm = TRUE), .groups = "drop") |>
  left_join(best_own_model_rt, by = c("method", "variant", "dataset"))

dir.create("data", showWarnings = FALSE)
save(met_summary_gen_swp, file = "data/met_summary_gen_swp.rda")
save(own_met_summary, file = "data/own_met_summary.rda")
