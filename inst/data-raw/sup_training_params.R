source(file.path(getwd(), "inst/data-raw/load_unet_training_metadata.R"))

inst_training_hyperparams_df <- build_training_hyperparams_df(
  full_img_ns_met_specs = full_img_ns_met_specs,
  gen_comp_pw_full_img_training_spec = gen_comp_pw_full_img_training_spec
)
save(
  inst_training_hyperparams_df,
  file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/inst_training_hyperparams_df.rda"
)

inst_training_hyperparam_unique_values_df <- build_training_hyperparam_unique_values_df(
  inst_training_hyperparams_df
)
