library(tidyverse)

bsdirr <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/inference/own_methods/full_pipeline"
cdate <- "06052026"
add_some_paths <- function(base_dir, split, mmddyyyy) {
  df <- read_csv(file.path(base_dir, split, "stitched", paste0("keyence_interagreement_seg_gt_vs_inst_pred_",mmddyyyy,".csv"))) |>
    mutate(
      variant = "own_method",
      method = "own_method",
      dataset = split
    )
}
splits <- c("keyence", "chem_screen", "combined")

full_pipeline_validation_inst_metrics <- lapply(splits, function(split) {
  add_some_paths(bsdirr, split, cdate)
}) |>
  bind_rows() |>
  filter(root_name != "summary")
save(full_pipeline_validation_inst_metrics, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/full_pipeline_validation_inst_metrics.rda")
