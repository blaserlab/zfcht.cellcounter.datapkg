---

editor_options: 
  markdown: 
    wrap: 72
---

# zfcht.cellcounter.datapkg.v9046 (development version)

- Added generalist_training_settings (per-run Cellpose-SAM, microSAM, and
  StarDist training settings read from run_config.json, config.json, and
  thresholds.json) and gen_train_hyperparam_table_df (the five-row
  hyperparameter summary table), built by
  inst/data-raw/gen_train_hyperparam.R. These replace the extraction code in
  the analysis project's sup_gen_train_hyperparam_table.R, which now only
  formats the table.
- BWB primary review of the package is complete.

# zfcht.cellcounter.datapkg.v9045 (development version)

- Removed data objects not used by the zf_im analysis repo: full_img_ns_rt_df,
  gfp_by_n_val_metrics, inst_comparision_obj, inst_training_hyperparams_df,
  runtime_component_summary_table, stardist_combined_train, and
  uw_by_n_val_metrics. Their data.R entries were removed where present.
- Fixed the data.R entry for updated_uw_by_n_val_metrics, which was
  documented under the name uw_by_n_val_metrics.

# zfcht.cellcounter.datapkg.v9044 (development version)

- Added latency_f1_component_df and own_latency_wide (U-Net pipeline latency
  by component), built from own_method_latency_df by
  inst/data-raw/own_method_latency_components.R. These replace code in the
  zf_im analysis repo's latency_sgl_img_f1_scatter.R; verified identical to
  the previously computed objects.

# zfcht.cellcounter.datapkg.v9043 (development version)

- Removed the raw cellpose_inf, stardist_inf, and microsam_inf exports (and
  their R/data.R documentation). Nothing in the zf_im analysis repo used them
  directly -- only cellpose_sam_res/stardist_res/ms_sam_res (already added in
  v9042) were consumed, and that repo now reads those objects from this
  package directly. inst/data-raw/generalist_best_run_summaries.R and
  load_inference.R are retained for provenance but are no longer re-runnable
  without first restoring the raw tables.

# zfcht.cellcounter.datapkg.v9042 (development version)

- Added 9 new derived data objects, each built from existing package objects
  by a new inst/data-raw/*.R script (loading the existing .rda inputs
  directly, not re-running their upstream pipelines): best_current_own_runs,
  plot_metrics_tbl, best_gen_sgl_img_latency_df, best_own_method_throughput,
  best_gen_throughput_df, met_summary_gen_swp, own_met_summary,
  dataset_sim_mat, dataset_hc. These replicate processing code previously
  duplicated/centralized in the zf_im analysis repo's R/global_objects.R and
  R/figs/staging/gen_ds_heatmap_sh.R; verified to exactly reproduce the
  current analysis repo's computed values.
- Added 3 new derived objects (cellpose_sam_res, stardist_res, ms_sam_res),
  the best-run summaries built from cellpose_inf/stardist_inf/microsam_inf via
  summarise_and_get_best_run_df(). The raw cellpose_inf/stardist_inf/
  microsam_inf exports are retained for now (not used directly elsewhere in
  the analysis repo) and can be retired once the analysis repo is updated to
  consume the _res objects directly.
- Documented gen_tab (previously undocumented) and all 12 new objects above;
  these new documentation blocks are flagged in R/data.R for human review.

# zfcht.cellcounter.datapkg.v9000 (development version)

- Initial submission with interhuman agreement + own dataset summary

# zfcht.cellcounter.datapkg.v9001 (development version)

- Ensure Roxygen loaded

# zfcht.cellcounter.datapkg.v9002 (development version)

- Loaded in embeddings + imagewise, cellwise gen ds comparision

# zfcht.cellcounter.datapkg.v9003 (development version)

- brad rebuild to debug loading errors

# zfcht.cellcounter.datapkg.v9005 (development version)

- changed lazydata: false

# zfcht.cellcounter.datapkg.v9006 (development version)

- added stray rda files to pacakge
- gen_ds_pal and rownames_g... are just character vectors and should be incorporated into the code probably

# zfcht.cellcounter.datapkg.v9007 (development version)

- added f1 runs + cht final training data to package

# zfcht.cellcounter.datapkg.v9008 (development version)

- added more f1 runs - esp cht-cropping runs

# zfcht.cellcounter.datapkg.v9009 (development version)

- fixed paths to rt training metrics

# zfcht.cellcounter.datapkg.v9010 (development version)

- add first batch of own method hspc training data + fix cellpose combined ap metrics path

# zfcht.cellcounter.datapkg.v9011 (development version)

- add inst seg

# zfcht.cellcounter.datapkg.v9012 (development version)

- add comb no scale + micro-sam patchwise chem screen runs

# zfcht.cellcounter.datapkg.v9013 (development version)

- add full pipeline runs for own method cht + hspc

# zfcht.cellcounter.datapkg.v9014 (development version)

- updated relabelling + stardist full_img combined run

# zfcht.cellcounter.datapkg.v9015 (development version)

- add in overlap paths

# zfcht.cellcounter.datapkg.v9016 (development version)

- add in cellpose-sam + stardist inference

# zfcht.cellcounter.datapkg.v9017 (development version)

- add in micro-sam keyence inference

# zfcht.cellcounter.datapkg.v9018 (development version)

- add in updated uw image instance seg object

# zfcht.cellcounter.datapkg.v9019 (development version)

- add micro sam chem screen inference

# zfcht.cellcounter.datapkg.v9020 (development version)

- messed up labelling

# zfcht.cellcounter.datapkg.v9021 (development version)

- add micro sam inference best runs

# zfcht.cellcounter.datapkg.v9022 (development version)

- more micro sam inference best runs

# zfcht.cellcounter.datapkg.v9023 (development version)

- add chem_screen treatments, uw, gfp, and updated cs microsam

# zfcht.cellcounter.datapkg.v9024 (development version)

- add chem_screen treatments, uw, gfp, and updated cs microsam w/ save

# zfcht.cellcounter.datapkg.v9025 (development version)

- add chem_screen keyence semantic--\> instance at goal diam = 15

# zfcht.cellcounter.datapkg.v9026 (development version)

- add fn counts for out-of-range stitiched gt

# zfcht.cellcounter.datapkg.v9027 (development version)

- add in cht cutoff data

# zfcht.cellcounter.datapkg.v9028 (development version)

- updated uw ablation data

# zfcht.cellcounter.datapkg.v9029 (development version)

- add in cht data w/ updated compute metrics

# zfcht.cellcounter.datapkg.v9030 (development version)

- add in cht data w/ updated compute metrics + inference table

# zfcht.cellcounter.datapkg.v9031 (development version)

- add in latency + throughput data + chem screen unusable

# zfcht.cellcounter.datapkg.v9032 (development version)

- forgot to save from above

# zfcht.cellcounter.datapkg.v9033 (development version)

- add in cv2_roi localization instance segmentation data

# zfcht.cellcounter.datapkg.v9034 (development version)

- saved wrong localization file

# zfcht.cellcounter.datapkg.v9035 (development version)

- messed up naming for full_pipeline_validation_inst_metrics

# zfcht.cellcounter.datapkg.v9036 (development version)

- new own model cv2_roi latency + throughput data

# zfcht.cellcounter.datapkg.v9037 (development version)

- moved saving data to this package from zf_im

# zfcht.cellcounter.datapkg.v9038 (development version)

- combined uw + own images dataset characterization

# zfcht.cellcounter.datapkg.v9039 (development version)

- move generalist model finetuning resizing data to datapkg

# zfcht.cellcounter.datapkg.v9040 (development version)

- actually save finetuning resizing data to datapkg

# zfcht.cellcounter.datapkg.v9041 (development version)

- updated documentation for gen_ds_pal and gen_ds_membership. These were duplicated in the analysis package. They were removed from there and retained here.\
- removed rownames_gen_ds_heatmap.rda which was not used anywhere along with its data.R entry.
- removed unet_training_hyperparams.Rda. The extension is malformed (case sensitive). It stored an object named unet_training_hyperparams_df, which was identical to a properly named and formatted .rda file already in the package. The malformed .Rda file was removed.
- cleaned up data.R:
- Escaped stray [bracket] placeholder text in @format item descriptions that roxygen2 misparsed as cross-reference links
- Removed an empty @details tag and unbalanced braces in two @details blocks
- Closed an unterminated \\describe{} block for microsam_inf that was producing a malformed .Rd file
- Removed a duplicate gen_comp_pw_full_img_rt_df documentation block
- Retargeted the CHT U-Net training-runtime doc block (previously misnamed gen_comp_pw_full_img_rt_df) to its correct object name, cht_seg_training_rt_df
