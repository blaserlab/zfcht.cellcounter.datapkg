# NOTE: this script's cellpose_inf/stardist_inf/microsam_inf outputs were
# retired from data/ (nothing in the zf_im analysis repo used them directly;
# see inst/data-raw/generalist_best_run_summaries.R for the derived objects
# that replaced them). This script is kept for provenance only.
library(glue)
library(tidyverse)
### all test split

## stardist
sd_key <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/stardist/keyence/stardist_oob_test_04202026_025016.csv") |>
  mutate(dataset = "keyence")
sd_cs <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/stardist/chem_screen/stardist_oob_test_w0of1_04212026_225556.csv") |>
  mutate(dataset = "chem_screen")
shared_sd_cols <- intersect(names(sd_key), names(sd_cs))
stardist_inf <- bind_rows(
  sd_key |> select(all_of(shared_sd_cols)),
  sd_cs  |> select(all_of(shared_sd_cols))
)
save(stardist_inf, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/stardist_inf.rda")

## cellpose
cp_key <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/cellpose_sam/keyence/cellpose_sam_oob_test_04202026_041147.csv") |>
  mutate(dataset = "keyence")
cp_cs_zero <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/cellpose_sam/chem_screen/cellpose_sam_oob_test_w0of2_04282026_094442.csv") |>
  mutate(dataset = "chem_screen")
cp_cs_one <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/cellpose_sam/chem_screen/cellpose_sam_oob_test_w1of2_04282026_094327.csv") |>
  mutate(dataset = "chem_screen")
shared_cp_cols <- Reduce(intersect, list(names(cp_key), names(cp_cs_zero), names(cp_cs_one)))
cellpose_inf <- bind_rows(
  cp_key |> select(all_of(shared_cp_cols)),
  cp_cs_zero  |> select(all_of(shared_cp_cols)),
  cp_cs_one  |> select(all_of(shared_cp_cols)),
)
save(cellpose_inf, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/cellpose_inf.rda")

## micro-sam
ms_base_dir <- "~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/micro_sam"
ms_key <- map_dfr(0:3, function(i) {
  read_csv(
    glue("{ms_base_dir}/keyence/micro_sam_oob_test_checkpoint_w{i}of4.csv"),
    show_col_types = FALSE
  ) |>
    mutate(dataset = "keyence")
})
ms_cs <- map_dfr(0:1, function(i) {
  read_csv(
    glue("{ms_base_dir}/chem_screen/micro_sam_oob_test_checkpoint_w{i}of2.csv"),
    show_col_types = FALSE
  ) |>
    mutate(dataset = "chem_screen")
})
shared_ms_cols <- Reduce(intersect, list(names(ms_key), names(ms_cs)))
microsam_inf <- bind_rows(
  ms_key |> select(all_of(shared_ms_cols)),
  ms_cs  |> select(all_of(shared_ms_cols))
  )
save(cellpose_inf, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/cellpose_inf.rda")
save(microsam_inf, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/microsam_inf.rda")

### all validation best

## stardist
sd_best_key <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/stardist/keyence/stardist_oob_validation_w0of1_04222026_085759.csv") |>
  mutate(dataset = "keyence")
sd_best_cs <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/stardist/chem_screen/stardist_oob_validation_w0of1_04222026_085709.csv") |>
  mutate(dataset = "chem_screen")
shared_sd_best_cols <- intersect(names(sd_best_key), names(sd_best_cs))
stardist_inf_best <- bind_rows(
  sd_best_key |> select(all_of(shared_sd_best_cols)),
  sd_best_cs  |> select(all_of(shared_sd_best_cols))
) |>
  filter(abs(threshold - 0.5) < 1e-3)
save(stardist_inf_best, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/stardist_inf_best.rda")

## cellpose-sam
cp_best_key <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/cellpose_sam/keyence/cellpose_sam_oob_validation_w0of1_04302026_100334.csv") |>
  mutate(dataset = "keyence")
cp_best_cs <- read_csv("~/network/X/Labs/Blaser/share/shared_projects/AI_Manuscript_Images/gen_swp/inference/cellpose_sam/chem_screen/cellpose_sam_oob_validation_w0of1_04302026_095904.csv") |>
  mutate(dataset = "chem_screen")
shared_cp_best_cols <- intersect(names(cp_best_key), names(cp_best_cs))
cellpose_inf_best <- bind_rows(
  cp_best_key |> select(all_of(shared_cp_best_cols)),
  cp_best_cs  |> select(all_of(shared_cp_best_cols))
) |> filter(abs(threshold - 0.5) < 1e-3)
save(cellpose_inf_best, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/cellpose_inf_best.rda")



ms_best_key <- read_csv(file.path(ms_base_dir, "keyence", "micro_sam_oob_validation_06012026_155715.csv")) |>
  mutate(dataset = "keyence")
ms_best_cs <- read_csv(file.path(ms_base_dir, "chem_screen", "micro_sam_oob_validation_06012026_155319.csv")) |>
  mutate(dataset = "chem_screen")
shared_ms_best_cols <- intersect(names(ms_best_key), names(ms_best_cs))
microsam_inf_best <- bind_rows(
  ms_best_key |> select(all_of(shared_ms_best_cols)),
  ms_best_cs  |> select(all_of(shared_ms_best_cols))
) |> filter(abs(threshold - 0.5) < 1e-3)
save(microsam_inf_best, file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/microsam_inf_best.rda")
