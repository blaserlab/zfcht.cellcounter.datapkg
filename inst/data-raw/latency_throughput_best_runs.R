# best_gen_sgl_img_latency_df / best_gen_throughput_df / best_own_method_throughput:
# per-(strategy, dataset, input scope) minimum-latency rows for generalist and
# own-method models, used by latency/throughput tables and figures.
#
# Derived from R/global_objects.R in the zf_im analysis repo.
library(dplyr)

load("data/gen_latency_throughput_dervied_obj.rda")
load("data/own_method_latency_df.rda")

best_gen_sgl_img_latency_df <- gen_latency_throughput_dervied_obj |>
  filter(comparison_dir == "main") |>
  group_by(strategy, dataset_name, input_scope) |>
  slice_min(ms_per_full_img_equiv, n = 1)

## batch_size - 16 were ran with only allowing for one root at time
best_own_method_throughput <- own_method_latency_df |>
  mutate(
    input_scope = tolower(trimws(as.character(input_scope))),
    batch_size = suppressWarnings(as.numeric(batch_size))
  ) |>
  group_by(strategy, dataset_name, input_scope) |>
  slice_min(ms_per_full_img_equiv, n = 1) |>
  ungroup()

best_gen_throughput_df <- gen_latency_throughput_dervied_obj |>
  filter(comparison_dir == "throughput") |>
  group_by(strategy, dataset_name, input_scope) |>
  slice_min(ms_per_full_img_equiv, n = 1) |>
  ungroup()

dir.create("data", showWarnings = FALSE)
save(best_gen_sgl_img_latency_df, file = "data/best_gen_sgl_img_latency_df.rda")
save(best_own_method_throughput, file = "data/best_own_method_throughput.rda")
save(best_gen_throughput_df, file = "data/best_gen_throughput_df.rda")
