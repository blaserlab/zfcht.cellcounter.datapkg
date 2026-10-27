# plot_metrics_tbl: combined per-image F1 table (interhuman + own_method +
# generalist-variant rows) used for the main F1-across-variants figure and
# the latency/F1 scatter.
#
# Derived from R/global_objects.R (lines building variant_metrics_tbl_*,
# interhuman_metrics_tbl, own_method_metrics_tbl, plot_metrics_tbl) in the
# zf_im analysis repo.
#
# `variants` / `method_order` / `dataset_order` are copied from that repo's
# R/globals.R -- keep these in sync if those vectors change there.
library(dplyr)

load("data/full_img_ns_met_df.rda")
load("data/gen_comp_pw_full_img_met_df.rda")
load("data/best_current_own_runs.rda")

variants <- c("no_scale", "full_img", "cht", "patchwise")

method_order <- c(
  "interhuman", "chem_screen", "keyence", "combined",
  "own_method", "cellpose_sam", "micro_sam", "stardist",
  "stardist_noscale",
  "stardist_50", "stardist_75", "stardist_100"
)

dataset_order <- c("keyence", "chem_screen", "combined")

variant_metrics_tbl_noscale <- full_img_ns_met_df |>
  mutate(variant = "no_scale") |>
  filter(variant %in% variants, method != "interhuman") |>
  mutate(plot_variant = variant)

variant_metrics_tbl_scale <- gen_comp_pw_full_img_met_df |>
  filter(variant %in% variants, method != "interhuman") |>
  mutate(plot_variant = variant)

shared_cols <- intersect(
  names(variant_metrics_tbl_scale),
  names(variant_metrics_tbl_noscale)
)

variant_metrics_tbl <- bind_rows(
  variant_metrics_tbl_scale |> select(all_of(shared_cols)),
  variant_metrics_tbl_noscale |> select(all_of(shared_cols))
)

interhuman_metrics_tbl <- gen_comp_pw_full_img_met_df |>
  filter(method == "interhuman") |>
  mutate(
    plot_variant = "interhuman",
    method = "interhuman"
  )

own_method_metrics_tbl <- best_current_own_runs |>
  mutate(
    plot_variant = "own_method",
    method = "own_method"
  )

plot_metrics_tbl <- bind_rows(
  interhuman_metrics_tbl,
  own_method_metrics_tbl,
  variant_metrics_tbl
) |>
  select(file, method, dataset, plot_variant, f1) |>
  mutate(
    method = factor(
      method,
      levels = c(
        "interhuman",
        "own_method",
        setdiff(intersect(method_order, unique(method)), c("interhuman", "own_method"))
      )
    ),
    dataset = factor(dataset, levels = intersect(dataset_order, unique(dataset))),
    plot_variant = factor(plot_variant, levels = c("interhuman", "own_method", variants))
  )

dir.create("data", showWarnings = FALSE)
save(plot_metrics_tbl, file = "data/plot_metrics_tbl.rda")
