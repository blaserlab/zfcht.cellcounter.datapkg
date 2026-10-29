library(tidyverse)
library(usethis)
library(checkhelper)


keyence_annot_agmt <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_06172024/inter_human_agreement_results/interagreement_annika_keyence_02162026_06172024.csv") |>
  # Drop the aggregate row and the red_11 image (malformed data entry)
  filter(root_name != "summary", !str_ends(root_name, "_red_11")) |>
  # Placeholder/legacy columns that are only populated for the summary row
  select(-c(matched_cell_ids, unmatched_points, unmatched_cell_ids, count_sec_annotator))
chem_screen_annot_agmt <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_10122024_20x_counted/inter_human_agreement_results/interagreement_annika_chemscreen_02162026_10_12_2024.csv") |>
  # Drop the aggregate row
  filter(root_name != "summary") |>
  # Placeholder/legacy columns that are only populated for the summary row
  select(-c(matched_cell_ids, unmatched_points, unmatched_cell_ids, count_sec_annotator))
save(keyence_annot_agmt, file = "/workspace/brad_workspace/zfcht.cellcounter.datapkg/data/keyence_annot_agmt.rda")
save(chem_screen_annot_agmt, file = "/workspace/brad_workspace/zfcht.cellcounter.datapkg/data/chem_screen_annot_agmt.rda")

own_dbs_image_simplemetrics_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/prelim_paper_viz/own_dataset_summary/imagewise_own_datasets_basic.csv") |>
  # drop malformed entries: images missing a segmentation or JSON file (20
  # chem_screen images, including the duplicated G4_12092025 .tif/.tiff pair
  # that share one seg/JSON path)
  filter(seg_and_json)
own_dbs_cell_simplemetrics_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/prelim_paper_viz/own_dataset_summary/cellwise_own_datasets_basic.csv") |>
  # keep only cells from the images retained in the image-level table
  semi_join(own_dbs_image_simplemetrics_df, by = "image_path")
save(own_dbs_cell_simplemetrics_df, file = "data/own_dbs_cell_simplemetrics_df.rda")
save(own_dbs_image_simplemetrics_df, file = "data/own_dbs_image_simplemetrics_df.rda")

gen_comp_gt_imagewise_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_image_metrics_ms.csv")
gen_comp_gt_cellwise_df <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/torchem_dataset_download/all_roi_metrics_ms.csv")
save(gen_comp_gt_imagewise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_gt_imagewise_df.rda")
save(gen_comp_gt_cellwise_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_gt_cellwise_df.rda")
embed_cos_max <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embedding_cosine_matrix.csv")
save(
  embed_cos_max,
  file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/embed_cos_max.rda",
  compress = "xz"
)
embed_raw <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/found_model_comparision/prelim_paper_viz/benchmark_comp/embeddings.csv")
save(embed_raw, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/embed_raw.rda")
