# Supplementary table: generalist-model training hyperparameters.
#
# The table contents are built in inst/data-raw/gen_train_hyperparam.R
# (reads run_config.json files on network storage); this script only formats.

# data objects ----------------------------------------------------------
load(here::here("data", "gen_train_hyperparam_table_df.rda"))

gen_train_hyperparam_table <- gen_train_hyperparam_table_df |>
  gt() |>
  fmt_markdown(columns = everything()) |>
  tab_options(
    table.width = px(672),   # 7 inches at 96 dpi
    table.font.size = px(8),
    data_row.padding = px(3),
    column_labels.padding = px(4)
  )
