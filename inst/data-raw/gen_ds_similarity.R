# dataset_sim_mat / dataset_hc: dataset x dataset mean pairwise cosine
# similarity matrix (+ its average-linkage clustering on 1 - similarity) used
# by gen_ds_heatmap_sh.R. Moved here because the aggregation is expensive
# (hand-optimized in the analysis repo for ~300x speedup over a long-format
# join/summarise) and not something that needs to be recomputed on every
# analysis run.
#
# Derived from R/figs/staging/gen_ds_heatmap_sh.R (section 1) in the zf_im
# analysis repo.
library(dplyr)
library(tidyr)
library(tibble)

load("data/embed_raw.rda")
load("data/embed_cos_max.rda")

embed_map <- embed_raw |>
  separate_wider_delim(
    key,
    delim    = ":",
    names    = c("dataset", "subdataset"),
    too_few  = "align_start",
    too_many = "merge"
  ) |>
  mutate(across(c(dataset, subdataset), ~ na_if(.x, ""))) |>
  select(dataset, path)

embed_sim_mat <- embed_cos_max |>
  column_to_rownames("path") |>
  as.matrix()

embed_dataset <- embed_map$dataset[match(rownames(embed_sim_mat), embed_map$path)]
dataset_n <- table(embed_dataset)
dataset_block_sums <- rowsum(t(rowsum(embed_sim_mat, embed_dataset)), embed_dataset)
dataset_sim_mat <- dataset_block_sums |>
  sweep(1, dataset_n[rownames(dataset_block_sums)], "/") |>
  sweep(2, dataset_n[colnames(dataset_block_sums)], "/") |>
  t()

# neurips has no ground-truth metrics yet; entries for other dataset pairs
# are independent of it, so dropping it here needs no recomputation
dataset_sim_mat <- dataset_sim_mat[
  rownames(dataset_sim_mat) != "neurips",
  colnames(dataset_sim_mat) != "neurips"
]

# the chem_screen dataset is displayed under its current name everywhere
# downstream (heatmap axes, QC boxplot axis); membership codes are untouched
recode_display <- function(x) recode(x, chem_screen = "opera_phenix")

dimnames(dataset_sim_mat) <- list(
  recode_display(rownames(dataset_sim_mat)),
  recode_display(colnames(dataset_sim_mat))
)

# average-linkage clustering on 1 - cosine similarity.
dataset_hc <- hclust(as.dist(1 - dataset_sim_mat), method = "average")

dir.create("data", showWarnings = FALSE)
save(dataset_sim_mat, file = "data/dataset_sim_mat.rda")
save(dataset_hc, file = "data/dataset_hc.rda")
