# latency_f1_component_df / own_latency_wide: U-Net pipeline latency by
# component (CHT segmentation, CHT preprocessing, HSPC segmentation), averaged
# per dataset weighted by number of inputs.
#
# Derived from R/figs/staging/latency_sgl_img_f1_scatter.R in the zf_im
# analysis repo.
library(dplyr)
library(tidyr)

load("data/own_method_latency_df.rda")

stopifnot(
  "own_method_latency_df must contain n_inputs" =
    "n_inputs" %in% names(own_method_latency_df)
)

dataset_order <- c("keyence", "chem_screen", "combined")

# Mean latency (ms per full-image equivalent) by dataset and component, for the
# full latency table ("all") and the single-image subset ("sgl_img"). Rows are
# averaged weighted by number of inputs. "combined" prep/cht latency, when not
# measured directly, is the n_inputs-weighted mean of keyence and chem_screen.
own_component_df <- own_method_latency_df |>
  mutate(
    dataset_name = as.character(dataset_name),
    input_scope = as.character(input_scope) |>
      tolower() |>
      trimws() |>
      gsub("[^a-z0-9]+", "_", x = _) |>
      gsub("(^_+|_+$)", "", x = _),
    batch_size = suppressWarnings(as.numeric(batch_size)),
    latency_ms = suppressWarnings(as.numeric(ms_per_full_img_equiv)),
    n_inputs = suppressWarnings(as.numeric(n_inputs))
  ) |>
  # batch_size 16 runs only allowed one root at a time
  (\(d) {
    bind_rows(
      all = d,
      sgl_img = filter(
        d,
        (input_scope == "cht" & batch_size == 1) |
          (input_scope == "hspc" & batch_size == 16) |
          input_scope == "prep"
      ),
      .id = "latency_set"
    )
  })() |>
  filter(
    dataset_name %in% dataset_order,
    input_scope %in% c("cht", "prep", "hspc"),
    !is.na(latency_ms)
  ) |>
  summarise(
    latency_ms = weighted.mean(
      latency_ms,
      w = if_else(is.na(n_inputs) | n_inputs <= 0, 0, n_inputs)
    ),
    n_inputs = sum(n_inputs, na.rm = TRUE),
    .by = c(latency_set, dataset_name, input_scope)
  ) |>
  (\(d) {
    d |>
      filter(
        dataset_name %in% c("keyence", "chem_screen"),
        input_scope %in% c("prep", "cht"),
        n_inputs > 0
      ) |>
      summarise(
        latency_ms = weighted.mean(latency_ms, w = n_inputs),
        n_inputs = sum(n_inputs),
        .by = c(latency_set, input_scope)
      ) |>
      mutate(dataset_name = "combined") |>
      anti_join(d, by = c("latency_set", "dataset_name", "input_scope")) |>
      bind_rows(d)
  })()

stopifnot(
  "combined prep/cht latency missing" = own_component_df |>
    filter(dataset_name == "combined", input_scope %in% c("prep", "cht")) |>
    distinct(latency_set, input_scope) |>
    nrow() == 4
)

latency_f1_component_df <- own_component_df |>
  filter(latency_set == "all", latency_ms > 0) |>
  transmute(
    strategy = "own_method",
    dataset_name,
    latency_component = factor(
      recode(
        input_scope,
        cht = "CHT segmentation",
        prep = "CHT preprocessing",
        hspc = "HSPC segmentation"
      ),
      levels = c("CHT segmentation", "CHT preprocessing", "HSPC segmentation")
    ),
    component_latency_s = latency_ms / 1000
  )

own_latency_wide <- own_component_df |>
  filter(latency_set == "sgl_img") |>
  pivot_wider(
    id_cols = dataset_name,
    names_from = input_scope,
    values_from = latency_ms,
    names_glue = "{input_scope}_ms"
  )

dir.create("data", showWarnings = FALSE)
save(latency_f1_component_df, file = "data/latency_f1_component_df.rda")
save(own_latency_wide, file = "data/own_latency_wide.rda")
