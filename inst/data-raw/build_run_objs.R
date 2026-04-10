library(tidyverse)
source(file.path(getwd(), "/inst/data-raw/load_all_runs.R"))

FULL_IMG_OD = "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/full_img"

##### FIGURE 1 -- NO RESCALING -------------------------------------------######

full_img_ns_met_specs <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam", "cellpose_sam", "stardist", "micro_sam", "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence", "chem_screen", "chem_screen", "chem_screen", "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",  "full_img",  "full_img",  "full_img",  "full_img",  "full_img"),
  inst_df_csv = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "validation_results_040126.csv"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "microsam_validation_04012026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "validation_results_040126.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_validation_04022026_inst_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "microsam_validation_04022026_inst_metrics.csv"),
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_10122024_20x_counted/inter_human_agreement_results/interagreement_annika_chemscreen_02162026_10_12_2024.csv",
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_06172024/inter_human_agreement_results/interagreement_annika_keyence_02162026_06172024.csv"
  ),
  run_config_json = c(
    NA,
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "run_config.json"),
    NA,
    NA,
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "run_config.json"),
    NA,
    NA,
    NA
  ),
  filter_fps = c(FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE)
)

full_img_ns_met_df <- build_metrics_df(full_img_ns_met_specs, thresh_val = 0.5) |>
  filter(file != "summary.png" | root_name != "summary")

save(full_img_ns_met_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/full_img_ns_met_df.rda")

full_img_ns_rt_specs <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam", "cellpose_sam", "stardist", "micro_sam", "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence", "chem_screen", "chem_screen", "chem_screen", "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",  "full_img",  "full_img",  "full_img",  "full_img",  "full_img"),
  train_epoch_csv = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "cellpose_cpsam_040126_lr5e-05_ft0.7_ct-1.0_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_040126_lr5e-05_ft0.4_ct-0.5_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04012026_epoch_metrics.csv"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_epoch_metrics.csv"),
    NA,
    NA
  ),
  train_sum_json = c(
    file.path(FULL_IMG_OD, "keyence", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.7_ct-1.0", "cellpose_cpsam_040126_lr5e-05_ft0.7_ct-1.0_training_summary.json"),
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04022026_training_summary.json"),
    file.path(FULL_IMG_OD, "keyence", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "cellpose_sam_noscale", "cpsam_040126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_040126_lr5e-05_ft0.4_ct-0.5_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "stardist_stardist_vers_fluo_finetune_04012026_training_summary.json"),
    file.path(FULL_IMG_OD, "chem_screen", "micro_sam_noscale", "micro_sam_microsam_imgs_vit_b_lm_04012026_04012026_training_summary.json"),
    NA,
    NA
  ),
  run_config_json = c(
    NA,
    file.path(FULL_IMG_OD, "keyence", "stardist_noscale", "run_config.json"),
    NA,
    NA,
    file.path(FULL_IMG_OD, "chem_screen", "stardist_noscale", "run_config.json"),
    NA,
    NA,
    NA
  ),
)


full_img_ns_rt_df <- build_runtime_df(full_img_ns_rt_specs)
save(full_img_ns_rt_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/full_img_ns_rt_df.rda")

##### FIGURE 1 -- 50% RESCALING -------------------------------------------######
OPT_OD = "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp"

gen_comp_pw_full_img_spec <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam", "stardist", "cellpose_sam", "micro_sam", "stardist", "cellpose_sam", "stardist", "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence", "chem_screen", "keyence", "keyence", "keyence", "chem_screen", "chem_screen", "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",  "full_img", "patchwise",  "patchwise",  "patchwise",  "patchwise",  "patchwise", "full_img", "full_img"),
  inst_df_csv = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "validation_results_033126.csv"),
    file.path(OPT_OD, "full_img", "keyence", "stardist_50pct", "val_stardist_vers_fluo_finetune_start_2D_versatile_fluo_03232026_ap_metrics.csv"),
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "microsam_validation_04032026_inst_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "val_stardist_vers_fluo_finetune_start_2D_versatile_fluo_03272026_ap_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "validation", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "cellpose_sam_custom_sf_8", "validation", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "crop_and_rotated_cellcounts_04_08_2026.csv"),
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_10122024_20x_counted/inter_human_agreement_results/interagreement_annika_chemscreen_02162026_10_12_2024.csv",
    "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/second_annot_images/AC_annotated_06172024/inter_human_agreement_results/interagreement_annika_keyence_02162026_06172024.csv"
  ),
  run_config_json = c(
    NA,
    file.path(OPT_OD, "full_img", "keyence", "stardist_50pct", "run_config.json"),
    NA,
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "run_config.json"),
    NA,
    NA,
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "run_config.json"),
    NA,
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "run_config.json"),
    NA,
    NA
  ),
  filter_fps = c(FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE)
)

gen_comp_pw_full_img_met_df <- build_metrics_df(gen_comp_pw_full_img_spec, thresh_val = 0.5) |>
  filter(file != "summary.png" | root_name != "summary")
save(gen_comp_pw_full_img_met_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_pw_full_img_met_df.rda")

gen_comp_pw_full_img_training_spec <- tibble(
  method = c("cellpose_sam", "stardist", "micro_sam", "stardist", "cellpose_sam", "micro_sam", "stardist", "cellpose_sam", "stardist", "interhuman", "interhuman"),
  dataset = c("keyence", "keyence", "keyence", "chem_screen", "keyence", "keyence", "keyence", "chem_screen", "chem_screen", "chem_screen", "keyence"),
  variant = c("full_img", "full_img",  "full_img",  "full_img", "patchwise",  "patchwise",  "patchwise",  "patchwise",  "patchwise", "full_img", "full_img"),
  train_epoch_csv = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_033126_lr5e-05_ft0.4_ct-0.5_epoch_metrics.csv"),
    NA,
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04032026_04032026_epoch_metrics.csv"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_03272026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040726_lr5e-05_ft0.4_ct0.0_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04062026_04062026_epoch_metrics.csv"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04052026_epoch_metrics.csv"),
    NA,
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04072026_epoch_metrics.csv"),
    NA,
    NA
  ),
  train_sum_json = c(
    file.path(OPT_OD,"full_img", "keyence", "cellpose_sam_50pct", "cpsam_033126_lr5e-05_ft0.4_ct-0.5", "cellpose_cpsam_033126_lr5e-05_ft0.4_ct-0.5_training_summary.json"),
    NA,
    file.path(OPT_OD, "full_img", "keyence", "micro_sam_50pct", "micro_sam_microsam_imgs_vit_b_lm_04032026_04032026_training_summary.json"),
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "stardist_stardist_vers_fluo_finetune_03272026_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "cellpose_sam_custom_sf_8", "cpsam_040726_lr5e-05_ft0.4_ct0.0", "cellpose_cpsam_040726_lr5e-05_ft0.4_ct0.0_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "micro_sam_custom_sf_8", "micro_sam_microsam_imgs_vit_b_lm_04062026_04062026_training_summary.json"),
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04052026_training_summary.json"),
    NA,
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "stardist_stardist_vers_fluo_finetune_04072026_training_summary.json"),
    NA,
    NA
  ),
  run_config_json = c(
    NA,
    file.path(OPT_OD, "full_img", "keyence", "stardist_50pct", "run_config.json"),
    NA,
    file.path(OPT_OD, "full_img", "chem_screen", "stardist_50pct", "run_config.json"),
    NA,
    NA,
    file.path(OPT_OD, "patches", "keyence", "stardist_75pct", "run_config.json"),
    NA,
    file.path(OPT_OD, "patches", "chem_screen", "stardist_75pct", "run_config.json"),
    NA,
    NA
  ),
)

gen_comp_pw_full_img_rt_df <- build_runtime_df(gen_comp_pw_full_img_training_spec)
save(gen_comp_pw_full_img_rt_df, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_comp_pw_full_img_rt_df.rda")
