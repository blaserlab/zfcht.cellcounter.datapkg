library(tidyverse)
metric <- "f1"
bsdirr <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/inference/own_methods/full_pipeline"
cdate <- "06052026"
ndate <- "07172026"
add_some_paths_legacy <- function(base_dir, split, mmddyyyy) {
  df <- read_csv(file.path(base_dir, split, "stitched", paste0("keyence_interagreement_seg_gt_vs_inst_pred_",mmddyyyy,".csv"))) |>
    mutate(
      variant = "own_method",
      method = "own_method",
      dataset = split
    )
}
add_some_paths <- function(base_dir, split, mmddyyyy) {
  df <- read_csv(file.path(base_dir, split, "stitched", paste0(split, "_interagreement_seg_gt_vs_inst_pred_",mmddyyyy,".csv"))) |>
    mutate(
      variant = "own_method",
      method = "own_method",
      dataset = split
    ) |>
    mutate(
      f1 = if_else(
        2 * tp + fp + fn > 0,
        2 * tp / (2 * tp + fp + fn),
        NA_real_
      )
    )
}
splits <- c("keyence", "chem_screen", "combined")

splits <- c("keyence", "chem_screen", "combined")

full_pipeline_validation_inst_metrics <- lapply(splits, function(split) {
  add_some_paths_legacy(bsdirr, split, cdate)
}) |>
  bind_rows() |>
  filter(root_name != "summary")

new_legacy_inst_metrics <- lapply(splits, function(split) {
  add_some_paths(file.path(bsdirr, "legacy"), split, ndate)
}) |>
  bind_rows() |>
  filter(root_name != "summary")

new_cv2_inst_metrics <- lapply(splits, function(split) {
  add_some_paths(file.path(bsdirr, "upd_cv2_roi_local"), split, ndate)
}) |>
  bind_rows() |>
  filter(root_name != "summary")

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

metric_differences <- new_metrics |>
  left_join(
    original_metrics,
    by = c("dataset", "root_name")
  ) |>
  mutate(
    difference = new_value - original_value
  )

difference_plot <- ggplot(
  metric_differences,
  aes(
    x = difference,
    y = root_name,
    color = implementation
  )
) +
  geom_vline(
    xintercept = 0,
    color = "grey60",
    linewidth = 0.5,
    linetype = "dashed"
  ) +
  geom_point(
    position = position_dodge(width = 0.5),
    size = 2,
    alpha = 0.85
  ) +
  facet_grid(
    dataset ~ .,
    scales = "free_y",
    space = "free_y"
  ) +
  labs(
    x = paste0("Change in ", metric, " (new \u2212 original)"),
    y = NULL,
    color = "Implementation"
  ) +
  theme_bw() +
  theme(
    strip.text = element_text(face = "bold"),
    panel.grid.major.y = element_line(color = "grey92"),
    panel.grid.minor = element_blank(),
    legend.position = "top"
  )

difference_plot

metric_differences |>
  group_by(dataset, implementation) |>
  summarise(
    mean_difference = mean(difference, na.rm = TRUE),
    mean_absolute_difference = mean(abs(difference), na.rm = TRUE),
    .groups = "drop"
  )

save(full_pipeline_validation_inst_metrics, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/full_pipeline_validation_inst_metrics.rda")
