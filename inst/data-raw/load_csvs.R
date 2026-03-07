library(tidyverse)
library(usethis)
library(checkhelper)

stardist_combined_train <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/stardist/test_stardist_vers_fluo_finetune_start_2D_versatile_fluo_09172025_ap_metrics.csv") |>
  select(-c(...1, cellprob_threshold, inst_seg_type, ap))
save(stardist_combined_train, file = "data/stardist_combined_train.rda")

keyence_annot_agmt <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_06172024/inter_human_agreement_results/interagreement_annika_keyence_02162026_06172024.csv")
chem_screen_annot_agmt <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_10122024_20x_counted/inter_human_agreement_results/interagreement_annika_chemscreen_02162026_10_12_2024.csv")
save(keyence_annot_agmt, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/keyence_annot_agmt.rda")
save(chem_screen_annot_agmt, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/chem_screen_annot_agmt.rda")

own_dbs_cell_simplemetrics_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/prelim_paper_viz/own_dataset_summary/cellwise_own_datasets_basic.csv")
own_dbs_image_simplemetrics_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/prelim_paper_viz/own_dataset_summary/imagewise_own_datasets_basic.csv")
save(own_dbs_cell_simplemetrics_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/own_dbs_cell_simplemetrics_df.rda")
save(own_dbs_image_simplemetrics_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/own_dbs_image_simplemetrics_df.rda")

gen_comp_gt_imagewise_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_image_metrics_ms.csv")
gen_comp_gt_cellwise_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_roi_metrics_ms.csv")
save(gen_comp_gt_cellwise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_gt_cellwise_df")
save(gen_comp_gt_cellwise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_gt_cellwise_df")

embed_cos_max <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embedding_cosine_matrix.csv")
embed_raw <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embeddings.csv")
save(gen_comp_gt_imagewise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/own_dbs_cell_simplemetrics_df.rda")
save(gen_comp_gt_cellwise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/own_dbs_image_simplemetrics_df.rda")

## TEMP LOADING WHILE NO SERVER ACCESS DEL LATER
# gen_comp_gt_imagewise_df <- read_csv("X:/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_image_metrics_ms.csv")
# gen_comp_gt_cellwise_df <- read_csv("X:/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_roi_metrics_ms.csv")
# embed_cos_max <- read_csv("X:/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embedding_cosine_matrix.csv")
# embed_raw <- read_csv("X:/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embeddings.csv")
