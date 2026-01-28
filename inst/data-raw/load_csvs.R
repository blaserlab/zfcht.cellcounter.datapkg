library(tidyverse)
stardist_combined_train <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/stardist/test_stardist_vers_fluo_finetune_start_2D_versatile_fluo_09172025_ap_metrics.csv") |>
  select(-c(...1, cellprob_threshold, inst_seg_type, ap))
save(stardist_combined_train, file = "data/stardist_combined_train.rda")
