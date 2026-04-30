GEOM_PATH <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/shared_splits"
INF_CSV <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/gen_swp/own_train_val_paths.csv"

stitched_dirs <- own_hspc_validation_all |>
  distinct(best_json_path, dataset_source) |>
  mutate(
    validation_dir = file.path(dirname(best_json_path), "validation", "patches"),
    geom_config_path = file.path(dirname(dataset_source), "geom_config.json")
  )

write_csv(stitched_dirs, file = INF_CSV)
