library(fs)
library(tidyverse)

load_val_interagreement <- function(
    val_inference_dir,
    pattern = "_interagreement_.*\\.csv$"
) {
  val_inference_dir <- path_expand(val_inference_dir)

  if (!dir_exists(val_inference_dir)) {
    stop("val_inference_dir does not exist: ", val_inference_dir)
  }

  run_dirs <- dir_ls(val_inference_dir, type = "directory", recurse = FALSE)

  map_dfr(run_dirs, function(run_dir) {
    run_name <- path_file(run_dir)

    stitched_dir <- path(run_dir, "stitched")

    if (!dir_exists(stitched_dir)) {
      warning("No stitched directory found for: ", run_name)
      return(NULL)
    }

    csv_files <- dir_ls(
      stitched_dir,
      regexp = pattern,
      type = "file",
      recurse = FALSE
    )

    if (length(csv_files) == 0) {
      warning("No interagreement CSV found for: ", run_name)
      return(NULL)
    }

    if (length(csv_files) > 1) {
      warning(
        "Multiple interagreement CSVs found for: ",
        run_name,
        ". Using first: ",
        path_file(csv_files[1])
      )
    }

    csv_path <- csv_files[1]
    parsed <- tibble(run_name = run_name) %>%
      extract(
        run_name,
        into = c("hspc_model", "cht_model", "n_train_imgs"),
        regex = "^(.+)-(.+)_([0-9]+)$",
        remove = FALSE
      ) %>%
      mutate(n_train_imgs = as.integer(n_train_imgs))

    read_csv(csv_path, show_col_types = FALSE) %>%
      mutate(
        run_name = run_name,
        interagreement_csv = as.character(csv_path)
      ) %>%
      bind_cols(parsed %>% select(hspc_model, cht_model, n_train_imgs)) |>
      filter(root_name != "summary")
  })
}

bp <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/output/own_lab_sweep"
uw_by_n_val_metrics <- load_val_interagreement(file.path(bp, "uw_images/full_sweep_alt/val_inference_upd_cht_R"))
hspc_3em04_cht_3em04 <- load_val_interagreement(file.path(bp, "uw_images/full_sweep_upd/val_inference/hspc_3em04_cht_3em04")) |>
  mutate(run = "hspc_3em04_cht_3em04")
hspc_1em04_cht_1em04 <- load_val_interagreement(file.path(bp, "uw_images/full_sweep_upd/val_inference/hspc_1em04_cht_1em04")) |>
  mutate(run = "hspc_1em04_cht_1em04")
hspc_1em05_cht_1em05 <- load_val_interagreement(file.path(bp, "uw_images/full_sweep_upd/val_inference/hspc_1em05_cht_1em05")) |>
  mutate(run = "hspc_1em05_cht_1em05")
hspc_3em05_cht_3em05 <- load_val_interagreement(file.path(bp, "uw_images/full_sweep_upd/val_inference/hspc_3em05_cht_3em05")) |>
  mutate(run = "hspc_3em05_cht_3em05")

updated_uw_by_n_val_metrics <- rbind(hspc_3em04_cht_3em04, hspc_1em04_cht_1em04, hspc_1em05_cht_1em05, hspc_3em05_cht_3em05)

gfp_by_n_val_metrics <- load_val_interagreement(file.path(bp, "gfp_runx1/val_inference"))
save(updated_uw_by_n_val_metrics, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/updated_uw_by_n_val_metrics.rda")
save(uw_by_n_val_metrics, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/uw_by_n_val_metrics.rda")
save(gfp_by_n_val_metrics, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gfp_by_n_val_metrics.rda")
