library(tidyverse)
library(RColorBrewer)
library(colorspace)

# Assumes the package is loaded (e.g. via devtools::load_all()) so that
# embed_raw is already available.

# gen_model_train_set and method_color_map are maintained in the companion
# analysis repo (zf_im/R/globals.R) and duplicated here so this script is
# reproducible on its own. Keep these in sync if the upstream definitions
# change.
gen_model_train_set <- list(
  chem_screen = c("chem_screen"),
  keyence     = c("keyence"),
  micro_sam   = c("ctc", "tissuenet", "deepbacs",
                  "plantseg", "neurips", "dsb", "cellpose",
                  "omnipose", "orgasegment", "livecell", "embedseg"),
  cellpose_sam = c("tissuenet", "deepbacs",
                   "neurips", "dsb", "cellpose",
                   "omnipose", "livecell"),
  stardist    = c("dsb")
)

method_color_map <- c(
  "stardist"     = "#009E73",
  "stardist_noscale" = "#99D8C7",
  "stardist_50" = "#00543D",
  "stardist_75" = "#33B18F",
  "stardist_100" = "#99D8C7",
  "micro_sam"    = "#D55E00",
  "combined"   = "#CC79A7",
  "keyence"      = "#E41A1C",
  "chem_screen"  = "#B8860B",
  "chem_screen_large" = "#533c05",
  "cellpose_sam" = "#0072B2",
  "own_method" = "#CC79A7",
  "uw" = "#984EA3",
  "interhuman" = "grey55"
)

pick_farthest <- function(candidates, anchors, k = 5) {
  cand_lab <- as(hex2RGB(candidates), "LAB")@coords
  anc_lab  <- as(hex2RGB(anchors), "LAB")@coords

  d_to_anchor <- apply(cand_lab, 1, function(v) {
    min(sqrt(rowSums((anc_lab - matrix(v, nrow(anc_lab), 3, byrow = TRUE))^2)))
  })

  picked <- character(0)

  for (i in seq_len(k)) {
    if (length(picked) == 0) {
      idx <- which.max(d_to_anchor)
    } else {
      picked_lab <- as(hex2RGB(picked), "LAB")@coords
      d_to_picked <- apply(cand_lab, 1, function(v) {
        min(sqrt(rowSums((picked_lab - matrix(v, nrow(picked_lab), 3, byrow = TRUE))^2)))
      })
      idx <- which.max(pmin(d_to_anchor, d_to_picked))
    }

    picked <- c(picked, candidates[idx])
    candidates <- candidates[-idx]
    cand_lab <- cand_lab[-idx, , drop = FALSE]
    d_to_anchor <- d_to_anchor[-idx]
  }

  picked
}

## all the colors from main methods
anchors <- c("#E41A1C", "#B8860B", "#D55E00")

cands <- unique(unlist(lapply(
  rownames(brewer.pal.info),
  \(p) brewer.pal(brewer.pal.info[p, "maxcolors"], p)
)))

# remove very dark + very light
rgb_mat <- t(col2rgb(cands)) / 255

brightness <- rowMeans(rgb_mat)
chroma <- apply(rgb_mat, 1, max) - apply(rgb_mat, 1, min)

hex_ok <- cands[
  !(toupper(cands) %in% toupper(anchors)) &
    rowMeans(rgb_mat) > 0.25 &
    rowMeans(rgb_mat) < 0.75 &
    apply(rgb_mat, 1, max) < 0.92
]

## all the datasets
all_ds <- sort(unique(unlist(gen_model_train_set)))

gen_ds_membership <- tibble(dataset = all_ds) |>
  mutate(
    micro_sam    = dataset %in% gen_model_train_set$micro_sam,
    cellpose_sam = dataset %in% gen_model_train_set$cellpose_sam,
    stardist     = dataset %in% gen_model_train_set$stardist,
  ) |>
  mutate(
    membership_code = case_when(
      dataset %in% gen_model_train_set$keyence ~ "keyence",
      dataset %in% gen_model_train_set$chem_screen ~ "chem_screen",
      micro_sam & cellpose_sam & stardist ~ "micro+cellpose+stardist",
      micro_sam & cellpose_sam ~ "micro+cellpose",
      micro_sam & stardist ~ "micro+stardist",
      cellpose_sam & stardist ~ "cellpose+stardist",
      micro_sam ~ "micro_sam",
      cellpose_sam ~ "cellpose_sam",
      stardist ~ "stardist",
      TRUE ~ "none"
    )
  )

embed_labelled <- embed_raw %>%
  separate(
    key,
    into  = c("dataset", "subdataset"),
    sep   = ":",
    fill  = "right",
    extra = "merge"
  ) %>%
  mutate(across(c(dataset, subdataset), ~na_if(.x, ""))) |>
  left_join(gen_ds_membership |> select(dataset, membership_code), by = "dataset")

## getting all unique memberships
membership_levels <- sort(unique(embed_labelled$membership_code))
membership_levels

fixed_cols <- method_color_map[
  intersect(names(method_color_map), membership_levels)
]

n_needed_colors <- length(setdiff(membership_levels, names(fixed_cols)))

chosen <- pick_farthest(cands, anchors, k = n_needed_colors)

gen_ds_pal <- c(
  fixed_cols,
  setNames(chosen, setdiff(membership_levels, names(fixed_cols)))
)

dir.create("data", showWarnings = FALSE)
save(gen_ds_pal, file = "data/gen_ds_pal.rda")
save(gen_ds_membership, file = "data/gen_ds_membership.rda")
