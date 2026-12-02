#' Simple cell-level metrics for UW, Keyence, and chemical-screen images
#'
#' Cell-level summary metrics computed from ground-truth instance segmentations.
#' Each row corresponds to one cell instance in one image.
#'
#' @format A tibble with 18132 rows and 5 variables, covering 351 images
#'   (227 chem_screen, 104 keyence, 20 uw):
#' \describe{
#'   \item{\code{image_path}}{Character. Absolute path to the source image on the original
#'     author's machine (\code{/home/OSUMC.EDU/vesc06/...}); not portable.}
#'   \item{\code{seg_path}}{Character. Absolute path to the ground-truth instance mask
#'     (e.g., \code{*_seg.npy}); not portable.}
#'   \item{\code{cell_index}}{Numeric (whole-valued). Instance ID within the segmentation mask;
#'     runs from 1 to the number of cells in each image.}
#'   \item{\code{area}}{Numeric (whole-valued). Cell area in square pixels (px²) of the original image for
#'     \code{cell_index}. Median (range) by \code{img_type}: chem_screen 9 (5-50),
#'     keyence 8 (4-29), uw 164 (39-380).}
#'   \item{\code{img_type}}{Character. Image source: \code{"uw"} (387 cells),
#'     \code{"chem_screen"} (9962 cells), or \code{"keyence"} (7783 cells).}
#' }
#'
#' @details
#' The source CSV (\code{cellwise_own_datasets_basic.csv}) was generated upstream by the
#' Python script \code{simple_own_dataset_calc.py}, which is not part of this package.
#' It was imported and saved by \code{inst/data-raw/load_csvs.R}, which keeps only the
#' cells from the 351 images retained in \code{own_dbs_image_simplemetrics_df}; this
#' drops the 44 cells (from 2 images) that had a segmentation but no JSON file. Every
#' image therefore has a row in \code{own_dbs_image_simplemetrics_df}, and the number of
#' cells per image equals its \code{n_cells}.
#'
#' @seealso \code{\link{own_dbs_image_simplemetrics_df}}
#'
#' @source
#' Internal zebrafish CHT microscopy datasets (UW / Keyence / chemical-screen).
#'
#' @keywords datasets
"own_dbs_cell_simplemetrics_df"


#' Simple image-level metrics for UW, Keyence, and chemical-screen images
#'
#' Image-level summary metrics computed from ground-truth instance segmentations.
#' Each row corresponds to one image.
#'
#' @format A tibble with 351 rows and 15 variables (227 chem_screen, 104 keyence, 20 uw images):
#' \describe{
#'   \item{\code{image_path}}{Character. Absolute path to the source image on the original
#'     author's machine (\code{/home/OSUMC.EDU/vesc06/...}); not portable.}
#'   \item{\code{seg_path}}{Character. Absolute path to the ground-truth instance mask
#'     (e.g., \code{*_seg.npy}); not portable.}
#'   \item{\code{json_path}}{Character. Absolute path to the associated JSON annotation; not portable.}
#'   \item{\code{seg_exists}}{Logical. Whether \code{seg_path} existed on disk when the table was built; \code{TRUE} in every row.}
#'   \item{\code{json_exists}}{Logical. Whether \code{json_path} existed on disk when the table was built; \code{TRUE} in every row.}
#'   \item{\code{seg_and_json}}{Logical. Whether both segmentation and JSON files existed; \code{TRUE} in every row, because the import keeps only such images. The three flags are retained from the source table.}
#'   \item{\code{height}}{Numeric (whole-valued). Image height in pixels. Fixed within keyence (480)
#'     and uw (512); varies by image within chem_screen.}
#'   \item{\code{width}}{Numeric (whole-valued). Image width in pixels. Fixed within keyence (640)
#'     and uw (1024); varies by image within chem_screen.}
#'   \item{\code{n_unique_labels_including_bg}}{Numeric (whole-valued). Number of unique labels in the
#'     instance mask including background (0).}
#'   \item{\code{n_cells}}{Numeric (whole-valued). Number of cell instances in the image (unique labels
#'     excluding background); equals \code{n_unique_labels_including_bg - 1}.}
#'   \item{\code{area_mean}}{Numeric. Mean cell area (px²) across instances in the image.}
#'   \item{\code{area_median}}{Numeric. Median cell area (px²) across instances in the image.}
#'   \item{\code{area_min}}{Numeric. Minimum cell area (px²) across instances in the image.}
#'   \item{\code{area_max}}{Numeric. Maximum cell area (px²) across instances in the image.}
#'   \item{\code{img_type}}{Character. Image source: \code{"uw"}, \code{"chem_screen"}, or \code{"keyence"}.}
#' }
#'
#' @details
#' The source CSV (\code{imagewise_own_datasets_basic.csv}) was generated upstream by the
#' Python script \code{simple_own_dataset_calc.py}, which is not part of this package.
#' It was imported and saved by \code{inst/data-raw/load_csvs.R}, which drops the 20
#' Opera Phenix images in the source table (371 rows) that lack a segmentation or JSON
#' file: 18 with no segmentation file, and 2 with a segmentation but no JSON. These
#' include the duplicated \code{G4_12092025.tif} / \code{.tiff} pair, which shared one
#' segmentation and JSON path. All remaining rows have complete metrics.
#'
#' @seealso \code{\link{own_dbs_cell_simplemetrics_df}}
#'
#' @source
#' Internal zebrafish CHT microscopy datasets (UW / Keyence / chemical-screen).
#'
#' @keywords datasets
"own_dbs_image_simplemetrics_df"


#' keyence_annot_agmt
#'
#' Annotation agreement metrics for the Keyence training set.
#'
#' This dataset summarizes agreement between two Blaser-lab annotators:
#' instance-level ground-truth labels (first annotator) versus point-wise ROI
#' labels (second annotator). Matches are computed with one-to-one linear-sum
#' assignment (Hungarian algorithm), where ROI points within `min_pos_dis`
#' pixels (default: 3 px) of a cell centroid are treated as positives.
#'
#' @details
#' The first annotator is KO and the second is AC. The first annotator's
#' instances are treated as the predictions and the second annotator's points
#' as the reference, so `fp = count_first_annotator - tp` and
#' `fn = count_second_annotator - tp`.
#'
#' The table covers 48 Keyence images (72 hpf, runx:mCherry, imaged 06/24/2024),
#' one row per image.
#'
#' The upstream CSV (`interagreement_annika_keyence_02162026_06172024.csv`) was
#' generated by the Python script `run_annot_agreement.py`, which calls
#' `compute_annot_agreement_hungarian` from the `zf_cht_cell_counter` Python
#' package; neither is part of this R package. The CSV was imported and cleaned
#' by `inst/data-raw/load_csvs.R`.
#'
#' `f1` and `iou` are numerically identical in every row.
#'
#' @source
#' Internal zebrafish CHT microscopy Keyence dataset.
#'
#' @seealso [chem_screen_annot_agmt]
#'
#' @format A tibble with 48 rows (one per image) and 12 variables:
#' \describe{
#'   \item{root_name}{Image stem (character).}
#'   \item{count_first_annotator}{Cell count from the first annotator (KO), i.e. ground-truth instances (numeric, whole-valued; range 4-120).}
#'   \item{count_second_annotator}{Cell point count from the second annotator (AC) (numeric, whole-valued; range 13-112).}
#'   \item{nomatch_roi_pairs}{Unmatched second-annotator ROI point coordinates, as (first, second) coordinate pairs. One pair per false negative, so its length equals `fn` in every row. Stored as a Python `repr` string, e.g. `"[(np.int64(242), np.int64(471)), ...]"`; not directly parseable in R.}
#'   \item{nomatch_cell_indices}{Unmatched first-annotator (ground-truth) cell IDs (character). One ID per false positive, so its length equals `fp` in every row. Stored as a Python `repr` string, e.g. `"[np.uint16(12), ...]"`.}
#'   \item{tp}{True positives under centroid-distance matching (numeric).}
#'   \item{fp}{False positives: first-annotator instances with no matching second-annotator point (numeric).}
#'   \item{fn}{False negatives: second-annotator points with no matching first-annotator instance (numeric).}
#'   \item{precision}{`tp / (tp + fp)` (numeric).}
#'   \item{recall}{`tp / (tp + fn)` (numeric).}
#'   \item{f1}{F1 score (numeric).}
#'   \item{iou}{Dice-style overlap term in the implementation: `2tp / (2tp + fp + fn)` (numeric); identical to `f1`.}
#' }
"keyence_annot_agmt"

#' chem_screen_annot_agmt
#'
#' Annotation agreement metrics for the chemical-screen training set.
#'
#' This dataset summarizes agreement between two Blaser-lab annotators:
#' instance-level ground-truth labels (first annotator, KO) versus point-wise ROI
#' labels (second annotator, AC). Matches are computed with one-to-one linear-sum
#' assignment (Hungarian algorithm), where ROI points within `min_pos_dis`
#' pixels (default: 3 px) of a cell centroid are treated as positives. The first
#' annotator's instances are treated as the predictions and the second
#' annotator's points as the reference, so `fp = count_first_annotator - tp` and
#' `fn = count_second_annotator - tp`.
#'
#' @details
#' The table covers 40 20x chemical-screen images (one per well, counted
#' 10/12/2024), one row per image.
#'
#' The upstream CSV (`interagreement_annika_chemscreen_02162026_10_12_2024.csv`)
#' was generated by the Python script `run_annot_agreement.py`, which calls
#' `compute_annot_agreement_hungarian` from the `zf_cht_cell_counter` Python
#' package; neither is part of this R package. The CSV was imported and cleaned
#' by `inst/data-raw/load_csvs.R`.
#'
#' `f1` and `iou` are numerically identical in every row.
#'
#' @source
#' Internal zebrafish CHT microscopy Chem Screen dataset.
#'
#' @seealso [keyence_annot_agmt]
#'
#' @format A tibble with 40 rows (one per image) and 12 variables:
#' \describe{
#'   \item{root_name}{Image stem (character), the well ID prefixed by the date, e.g. `"10122024_B11"`.}
#'   \item{count_first_annotator}{Cell count from the first annotator (KO), i.e. ground-truth instances (numeric, whole-valued; range 12-70).}
#'   \item{count_second_annotator}{Cell point count from the second annotator (AC) (numeric, whole-valued; range 8-94).}
#'   \item{nomatch_roi_pairs}{Unmatched second-annotator ROI point coordinates, as (first, second) coordinate pairs. One pair per false negative, so its length equals `fn` in every row. Stored as a Python `repr` string; not directly parseable in R.}
#'   \item{nomatch_cell_indices}{Unmatched first-annotator (ground-truth) cell IDs (character). One ID per false positive, so its length equals `fp` in every row. Stored as a Python `repr` string.}
#'   \item{tp}{True positives under centroid-distance matching (numeric).}
#'   \item{fp}{False positives: first-annotator instances with no matching second-annotator point (numeric).}
#'   \item{fn}{False negatives: second-annotator points with no matching first-annotator instance (numeric).}
#'   \item{precision}{`tp / (tp + fp)` (numeric).}
#'   \item{recall}{`tp / (tp + fn)` (numeric).}
#'   \item{f1}{F1 score (numeric).}
#'   \item{iou}{Dice-style overlap term in the implementation: `2tp / (2tp + fp + fn)` (numeric); identical to `f1`.}
#' }
"chem_screen_annot_agmt"

#' Image-level ground truth label + image metrics from `a02_dataset_metrics_calc.py`
#'
#' One row per image patch processed by the benchmark comparison dataloader at `a01_install_comp_ds.py`.
#' These metrics summarize robust intensity distribution, foreground/background separation,
#' gradient-based background texture, ROI detectability prevalence, and foreground
#' occupancy.
#'
#' @details
#' The table covers 5738 images from 30 datasets (`dataset_id`): `cellpose:cyto`,
#' `chem_screen`, `deepbacs`, `dsb`, `keyence`, `omnipose`, `orgasegment`,
#' `plantseg:root`, `tissuenet`, nine `ctc:*` sets (`ctc:base` plus eight CTC
#' sub-datasets), four `embedseg:*` sets, and eight `livecell:*` sets. Most
#' datasets contribute 200 images; the range is 8 (`ctc:PhC-C2DL-PSC`) to 435
#' (`ctc:Fluo-N2DH-SIM+`). `(dataset_id, image_id)` is unique.
#'
#' `fg_frac`, `bg_frac`, `bg_px`, `fg_px`, `n_rois` and the `img_*` columns have
#' no `NA`. The `bg_*` columns (`bg_p01` to `bg_p99`, `bg_grad_median`,
#' `bg_grad_mad`) are `NA` in 80 images with no background pixels (74
#' `plantseg:root` and 6 `cellpose:cyto`, where `fg_frac` is 1). The `roi_*`
#' quantile columns are `NA` in 160 images with no foreground pixels or ROI
#' statistics, and `roi_pos_frac_z3` is `NA` in 158 of those.
#'
#' The metrics CSV (`all_image_metrics_ms.csv`, in the
#' `found_model_comparision/torchem_dataset_download` folder of the shared
#' AI_Manuscript_Images project) was generated by the Python script
#' `a02_dataset_metrics_calc.py`, which is not part of this package. It was
#' imported without modification and saved by `inst/data-raw/load_csvs.R`.
#' Intensities are converted to float32, subtract the image-wide fifth
#' percentile, and clamp negative values to zero. Gradients are Sobel
#' magnitudes after Gaussian smoothing (sigma 0.7 pixels). Foreground
#' quantiles pool all labeled pixels, so larger cells contribute more pixels;
#' they are not quantiles of per-cell medians. In contrast,
#' `roi_pos_frac_z3` gives each ROI equal weight. Intensities retain loader
#' units; no physical intensity or pixel-size calibration is applied.
#' The current source stabilizes occupancy denominators with `eps = 1e-8`.
#'
#' @format A tibble with 5738 rows (one per image) and 33 variables:
#' \describe{
#'   \item{dataset_id}{Character. Dataset source name provided by the loader, either a bare name (e.g. `"keyence"`) or `"<family>:<subdataset>"` (e.g. `"livecell:A172"`).}
#'   \item{image_id}{Integer-like identifier within `dataset_id`.}
#'   \item{n_rois}{Integer. Number of labeled ROIs (`labels > 0`) in the image.}
#'   \item{img_p01, img_p05, img_p25, img_p50, img_p75, img_p95, img_p99}{Numeric. Quantiles of baseline-corrected image intensity.}
#'   \item{bg_p01, bg_p05, bg_p25, bg_p50, bg_p75, bg_p95, bg_p99}{Numeric. Quantiles of baseline-corrected background pixels (`labels == 0`).}
#'   \item{roi_p01, roi_p05, roi_p25, roi_p50, roi_p75, roi_p95, roi_p99}{Numeric. Quantiles of baseline-corrected foreground pixels (`labels > 0`).}
#'   \item{img_dynamic_range}{Numeric. `img_p99 - img_p01`.}
#'   \item{bg_grad_median}{Numeric. Median Sobel gradient magnitude in background pixels.}
#'   \item{bg_grad_mad}{Numeric. Robust MAD of Sobel gradient magnitude in background pixels.}
#'   \item{roi_pos_frac_z3}{Numeric between 0 and 1. Unweighted fraction of ROIs with `roi_vs_bg_z > 3` (strict inequality); undefined ROI scores compare as FALSE. NA if there are no ROIs.}
#'   \item{bg_px}{Integer. Count of background pixels.}
#'   \item{fg_px}{Integer. Count of foreground pixels.}
#'   \item{bg_frac}{Numeric. `bg_px / (bg_px + fg_px + eps)`.}
#'   \item{fg_frac}{Numeric. `fg_px / (bg_px + fg_px + eps)`.}
#'   \item{bg_to_fg}{Numeric. `bg_px / fg_px` (with epsilon stabilization).}
#' }
#' @details
#' Intensities are converted to float32; three-channel inputs are converted
#' with weights 0.2126, 0.7152, 0.0722. The image-wide finite-pixel fifth
#' percentile is subtracted and negative results are clipped to zero. Intensity
#' units are those of the loader output, not calibrated physical units.
#' Gaussian smoothing (`sigma = 0.7` pixels by default) is used only for the
#' Sobel gradients and `S_dI`, not for the intensity quantiles or medians.
#' Pixel geometry refers to the processed loader output, not necessarily the
#' original acquisition. `roi_*` quantiles pool foreground pixels, so they
#' weight larger ROIs more heavily; `roi_pos_frac_z3` weights ROIs equally.
#' The script requests the loader's training split and 512 x 512 patches;
#' these characterization samples are not an independent evaluation split.
#' @source `python/experiments/benchmark_comp/a02_dataset_metrics_calc.py`
"gen_comp_gt_imagewise_df"

#' ROI-level detectability metrics
#'
#' One row per labeled ROI (`labels > 0`) with geometry, local neighborhood,
#' intensity contrast, and gradient-based edge detectability metrics. Image
#' patches come from the benchmark comparison dataloader at `a01_install_comp_ds.py`.
#' This is the ROI-level companion to [gen_comp_gt_imagewise_df].
#'
#' @details
#' The table has 539470 ROIs from the same 30 datasets (`dataset_id`) as
#' [gen_comp_gt_imagewise_df], from 192 ROIs (`ctc:DIC-C2DH-HeLa`) to 82829
#' (`livecell:BV2`). `(dataset_id, image_id, roi_id)` is unique, and ROI counts per
#' image equal `n_rois` in [gen_comp_gt_imagewise_df]. The 158 `chem_screen` images
#' with no ROIs have no rows here.
#'
#' Missing values:
#' \itemize{
#'   \item `nn1_dist_px` is `NA` (336 rows) for images with a single ROI.
#'   \item `nn5_dist_px` is `NA` (3350 rows) for images with 5 or fewer ROIs.
#'   \item All other columns have no `NA`. Twelve rows have `nn1_dist_px = 0`
#'     (two ROIs sharing a centroid).
#' }
#'
#' `robust_mad()` removes non-finite values, then calculates
#' `1.4826 * median(abs(x - median(x))) + 1e-12`.
#' In the supplied CSV, 5,284 ROIs (0.9795% of all rows, spanning 25 datasets)
#' have an MAD at this numerical floor. Floating-point precision accounts
#' for the stored value of approximately 9.99999996e-13.
#' These rings have zero MAD before regularization, but that does not mean
#' every pixel has the same intensity. Explaining any individual case
#' requires looking at the original image and mask.
#'
#' With round-trip parsing of the CSV values, all 539,470 rows exactly match
#' the stored score when calculated as
#' `(roi_med - outer_med) / (outer_mad + 1e-8)`.
#' This confirms that the stored scores include the additional 1e-8
#' denominator term, consistent with the checked-in `process_image()`
#' default. This term is separate from the 1e-12 added by `robust_mad()`.
#' Stored scores range from about -2.4198e10 to 2.3564e10.
#'
#' Of the ROIs at the MAD floor, 2,293 have zero contrast and a score of zero.
#' For the remaining 2,991, adding 1e-8 reduces the score to approximately
#' 1/10001 of the value calculated without it. The earlier statement that
#' it halves the score was incorrect.
#' Removing this term therefore makes a substantial difference for these
#' ROIs. The heatmap script recalculates the ratio without it and trims
#' the extreme 1% tails, so the plotted values differ from the stored scores.
#'
#' The metrics CSV (`all_roi_metrics_ms.csv`, in the
#' `found_model_comparision/torchem_dataset_download` folder of the shared
#' AI_Manuscript_Images project) was generated by the Python script
#' `a02_dataset_metrics_calc.py`, which is not part of this package. It was
#' imported without modification and saved by `inst/data-raw/load_csvs.R`.
#'
#' @seealso [gen_comp_gt_imagewise_df]
#'
#' @format A tibble with 539470 rows (one per ROI) and 21 variables:
#' \describe{
#'   \item{dataset_id}{Character. Dataset source name provided by the loader, either a bare name (e.g. `"keyence"`) or `"<family>:<subdataset>"` (e.g. `"livecell:A172"`).}
#'   \item{image_id}{Numeric (whole-valued) identifier within `dataset_id`.}
#'   \item{roi_id}{Numeric (whole-valued). ROI label value in the source mask.}
#'   \item{area_px}{Numeric (whole-valued). ROI area in square pixels (px²) of the processed loader output.}
#'   \item{equiv_diam_px}{Numeric. `2 * sqrt(area_px / pi)`, in pixels of the processed loader output.}
#'   \item{centroid_x, centroid_y}{Numeric. ROI centroid coordinates in pixels.}
#'   \item{r_band}{Integer. `clip(round(0.10 * equiv_diam_px), 1, 6)`, in pixels. Recorded but unused: the actual inner boundary is always ROI minus its erosion by `disk(1)`.}
#'   \item{r_outer}{Integer. `clip(round(0.20 * equiv_diam_px), 1, 10)`, in pixels; disk dilation radius for the outer ring.}
#'   \item{nn1_dist_px}{Numeric. Distance to nearest other ROI centroid. `NA` for single-ROI images.}
#'   \item{nn5_dist_px}{Numeric. Distance to the 5th nearest other ROI centroid. `NA` for images with 5 or fewer ROIs.}
#'   \item{roi_med}{Numeric. Median baseline-corrected intensity inside ROI.}
#'   \item{outer_med}{Numeric. Median baseline-corrected intensity in the dilated ROI minus the ROI itself. Other labeled cells are not excluded. If this ring is empty, all `labels == 0` pixels are used instead.}
#'   \item{outer_mad}{Numeric. Robust MAD of baseline-corrected intensity in local outer ring.}
#'   \item{roi_vs_bg_z}{Numeric. Robust contrast Z-score: `(roi_med - outer_med) / (outer_mad + eps)`.}
#'   \item{edge_g}{Numeric. Median Sobel gradient magnitude at ROI boundary pixels.}
#'   \item{bg_g}{Numeric. Median Sobel gradient magnitude in local outer ring.}
#'   \item{bg_g_mad}{Numeric. Robust MAD of Sobel gradient magnitude in local outer ring.}
#'   \item{S_edge}{Numeric. Edge-to-background gradient ratio: `edge_g / (bg_g + eps)`.}
#'   \item{S_gsnr}{Numeric. Gradient SNR-like score: `edge_g / (bg_g_mad + eps)`.}
#'   \item{S_dI}{Numeric. `(mean(Is[roi]) - mean(Is[outer])) / (std(Is[outer]) + eps)`, where `Is` is the Gaussian-smoothed baseline-corrected image and `std` uses population normalization (`ddof = 0`).}
#' }
#' Intensity preprocessing and coordinate units are described in
#' [gen_comp_gt_imagewise_df]. The current source default is `eps = 1e-8`
#' for score denominators, distinct from the `1e-12` added inside each MAD.
#' @source `a02_dataset_metrics_calc.py` (not part of this package)
"gen_comp_gt_cellwise_df"


#' CLIP image embeddings
#'
#' One row per sampled image patch encoded by CLIP (`model.encode_image`) after
#' L2 normalization. Images were processed by the benchmark comparison dataloader
#' at `a01_install_comp_ds.py`. The table includes source identifiers plus 512
#' embedding dimensions (`e0 ... e511`, the ViT-B/32 model).
#'
#' @details
#' The table has 4823 rows from 31 datasets (`key`): 200 patches for each of 22
#' keys (including `chem_screen`, `keyence`, `cellpose:cyto`, and the `livecell:*`
#' sets), 223 for `ctc:base`, and 25 for each of the eight other `ctc:*`
#' sub-datasets. Rows are sampled patches and do not correspond one-to-one to the
#' images in [gen_comp_gt_imagewise_df]. For example, `keyence` has 200 embeddings
#' but 104 images there, and `chem_screen` has 200 against 227.
#'
#' `path` is unique. The sample number in `path` is global across the table (e.g.
#' `cellpose:cyto` starts at `sample_00001600`), not per dataset. There are no `NA`
#' values. Row norms are 1 within float32 tolerance (0.9994 to 1.0005). 138 rows
#' (63 distinct vectors, in 10 datasets, mostly `embedseg:Mouse-Skull-Nuclei-CBG`,
#' `cellpose:cyto`, and `deepbacs`) share an identical embedding with another row.
#'
#' The upstream CSV (`embeddings.csv`, in the
#' `found_model_comparision/prelim_paper_viz/benchmark_comp` folder of the shared
#' AI_Manuscript_Images project) was generated by the Python script
#' `a03_clip_embed_comp.py`, which is not part of this package. It was imported
#' without modification and saved by `inst/data-raw/load_csvs.R`. It is used by
#' `inst/data-raw/gen_ds_similarity.R` and `inst/data-raw/gen_ds_colors.R`.
#'
#' @seealso [embed_cos_max], [dataset_sim_mat], [gen_comp_gt_imagewise_df]
#'
#' @format A tibble with 4823 rows (one per sampled image patch) and 514 variables:
#' \describe{
#'   \item{key}{Character. Dataset source name from the benchmark loader, either a bare name or `"<family>:<subdataset>"`.}
#'   \item{path}{Character. Unique sample id formatted as `<key>::sample_XXXXXXXX`.}
#'   \item{e0, e1, ..., e511}{Numeric. L2-normalized CLIP embedding coordinates.}
#' }
#' @source `a03_clip_embed_comp.py` (not part of this package)
"embed_raw"

#' Pairwise cosine similarity matrix of CLIP embeddings
#'
#' Square, symmetric matrix of cosine similarities between the sampled image
#' patches in [embed_raw] (processed by the benchmark comparison dataloader at
#' `a01_install_comp_ds.py`). Values are computed from the L2-normalized CLIP
#' embeddings as `S = X %*% t(X)`; a value of 1 means identical embeddings.
#'
#' @details
#' Rows and columns are in the same order as `embed_raw$path`, and the column
#' names equal the row `path` values. The matrix is 4823 by 4823 (plus the `path`
#' column) with no `NA` values and is exactly symmetric. Values range from 0.386 to
#' 1.0011 (median 0.835). The diagonal is about 1 (0.9989 to 1.0011); values
#' slightly above 1 are float32 rounding. 72 off-diagonal pairs have similarity of
#' at least 0.9999, corresponding to the duplicated embeddings noted in
#' [embed_raw]. Recomputing `X %*% t(X)` from [embed_raw] reproduces the stored
#' values to about 1e-6.
#'
#' The object is large (about 181 MB in memory) and is saved with `xz` compression.
#' Convert to a matrix with
#' `tibble::column_to_rownames(embed_cos_max, "path") |> as.matrix()`.
#'
#' The upstream CSV (`embedding_cosine_matrix.csv`, in the
#' `found_model_comparision/prelim_paper_viz/benchmark_comp` folder of the shared
#' AI_Manuscript_Images project) was generated by the Python script
#' `a03_clip_embed_comp.py`, which is not part of this package. It was imported
#' without modification and saved by `inst/data-raw/load_csvs.R`. It is used by
#' `inst/data-raw/gen_ds_similarity.R` to build [dataset_sim_mat] and
#' [dataset_hc].
#'
#' @seealso [embed_raw], [dataset_sim_mat], [dataset_hc]
#'
#' @format A tibble with 4823 rows and 4824 variables:
#' \describe{
#'   \item{path}{Character. Sample `path` id (row label), matching `embed_raw$path`.}
#'   \item{one column per sample path}{Numeric. Cosine similarity of the row's sample to the sample named by the column.}
#' }
#' @source `a03_clip_embed_comp.py` (not part of this package)
"embed_cos_max"

#' @title gen_ds_pal
#' @description Named vector of hex color codes giving a consistent fill
#' color for each generalist-model training-set membership category
#' (`membership_code` in [gen_ds_membership]), used when plotting the
#' generalist-dataset comparison heatmap and its legends.
#'
#' @details
#' Names are the `membership_code` values that actually occur in
#' [gen_ds_membership] (five of the ten possible codes). Colors for `micro_sam`,
#' `chem_screen` and `keyence` are fixed and come from the analysis
#' `method_color_map`, and the other two codes get the RColorBrewer colors
#' farthest (in CIELAB distance) from those three, chosen by `pick_farthest()` in
#' the data-raw script. A code with no entry here (e.g. `micro+stardist`) is
#' dropped from the legend by the heatmap script.
#'
#' @format A named character vector of length 5 of hex color codes:
#' \describe{
#'   \item{`micro_sam`}{`"#D55E00"`}
#'   \item{`chem_screen`}{`"#B8860B"`}
#'   \item{`keyence`}{`"#E41A1C"`}
#'   \item{`micro+cellpose`}{`"#253494"`}
#'   \item{`micro+cellpose+stardist`}{`"#ABD9E9"`}
#' }
#' @seealso [gen_ds_membership]
#' @source `inst/data-raw/gen_ds_colors.R`
"gen_ds_pal"


#' @title gen_ds_membership
#' @description For each source dataset used in the generalist model
#' comparison, indicates which generalist models (`micro_sam`,
#' `cellpose_sam`, `stardist`) were trained on it, plus a derived
#' `membership_code` summarizing that combination (or flagging the two
#' first-party datasets, `keyence` and `chem_screen`, which are not part of
#' any generalist training set).
#' @details
#' Rows are dataset families (`ctc`, `livecell`, `embedseg`, ...), matching the
#' part of `embed_raw$key` before the `:`, not individual sub-datasets such as
#' `livecell:A172`. Membership is therefore recorded at the family level: every
#' sub-dataset of a family is treated as in or out of a training set together.
#' No values are `NA`.
#'
#' The training-set lists (`gen_model_train_set`) are maintained in the analysis
#' repo's `R/globals.R` and copied into `inst/data-raw/gen_ds_colors.R`; keep them
#' in sync if the upstream definitions change. Per model, `micro_sam` covers 11 of
#' the 13 datasets, `cellpose_sam` covers 7, and `stardist` covers only `dsb`.
#'
#' `membership_code` is assigned in priority order: `keyence` and `chem_screen`
#' (the first-party datasets, with all three flags `FALSE`) take their own names;
#' otherwise the codes `micro+cellpose+stardist`, `micro+cellpose`,
#' `micro+stardist`, `cellpose+stardist`, `micro_sam`, `cellpose_sam`, `stardist`
#' are assigned from the flags in that order, and `"none"` if no flag is set.
#' Only five codes occur in the data (with number of datasets and of patches in
#' [embed_raw]): `micro+cellpose` (6; 2600), `micro_sam` (4; 1623),
#' `micro+cellpose+stardist` (1, `dsb`; 200), `keyence` (1; 200), and
#' `chem_screen` (1; 200). `micro+stardist`, `cellpose+stardist`, `cellpose_sam`,
#' `stardist`, and `"none"` are possible by the rule but do not occur.
#'
#' Downstream plotting code displays `chem_screen` as "Opera Phenix".
#' @format A tibble with 13 rows (one per dataset family) and 5 variables:
#' \describe{
#'   \item{\code{dataset}}{character. Source dataset family name (prefix of `embed_raw$key`).}
#'   \item{\code{micro_sam}}{logical. Was this dataset part of the micro-SAM generalist training set?}
#'   \item{\code{cellpose_sam}}{logical. Was this dataset part of the Cellpose-SAM generalist training set?}
#'   \item{\code{stardist}}{logical. Was this dataset part of the StarDist generalist training set?}
#'   \item{\code{membership_code}}{character. Derived category combining the above, or `"keyence"`/`"chem_screen"` for the first-party datasets; used to key [gen_ds_pal]. See Details for the priority rule.}
#'}
#' @seealso [gen_ds_pal], [embed_raw]
#' @source `inst/data-raw/gen_ds_colors.R`
"gen_ds_membership"

#' Training runtime and compute usage for generalist model comparisons
#'
#' Per-epoch training runtime, compute usage, and run-level metadata for the
#' generalist models (Cellpose-SAM, microSAM, StarDist) fine-tuned on each
#' dataset with each input-handling variant (rescaled full image, CHT crop, and
#' CHT patches).
#'
#' @format A data frame with 325 rows and 34 variables. Each row is one training
#' epoch record, and run-level columns are repeated on every row of the run.
#' The 27 method x variant x dataset groups (3 x 3 x 3) are each drawn from a
#' single training run, and a few runs are shared by several groups.
#' \describe{
#'   \item{\code{epoch}}{Training epoch index.}
#'   \item{\code{epoch_span}}{Number of logical epochs summarized by this record (10 in every row).}
#'   \item{\code{epoch_seconds}}{Runtime in seconds for the epoch record.}
#'   \item{\code{epoch_seconds_per_logical_epoch}}{Runtime in seconds standardized per logical epoch.}
#'   \item{\code{mean_step_seconds}}{Mean runtime in seconds per training step.}
#'   \item{\code{max_step_seconds}}{Maximum runtime in seconds among training steps.}
#'   \item{\code{samples_seen}}{Total number of samples processed.}
#'   \item{\code{throughput_samples_per_sec}}{Training throughput in samples per second.}
#'   \item{\code{cpu_ram_peak_gb}}{Peak CPU RAM usage in gigabytes for the epoch record.}
#'   \item{\code{gpu_vram_peak_gb}}{Peak GPU VRAM usage in gigabytes for the epoch record.}
#'   \item{\code{method}}{Character. Generalist model: \code{"cellpose_sam"}, \code{"micro_sam"}, or \code{"stardist"}.}
#'   \item{\code{dataset}}{Character. Dataset the model was trained on: \code{"keyence"}, \code{"chem_screen"}, or \code{"combined"}.}
#'   \item{\code{variant}}{Character. Input handling used in training: \code{"full_img"} (full image, rescaled), \code{"cht"} (cropped to the CHT), or \code{"patchwise"} (cropped and tiled into patches).}
#'   \item{\code{train_epoch_csv}}{Path to the per-epoch training metrics CSV file.}
#'   \item{\code{train_sum_json}}{Path to the run's training summary JSON file.}
#'   \item{\code{run_config_json}}{Path to the run configuration JSON file.}
#'   \item{\code{run_name}}{Unique run identifier. Each group has one run, but a few runs are shared by several groups.}
#'   \item{\code{host}}{Compute host on which the run was executed (the same host for all runs with a value).}
#'   \item{\code{gpu_type}}{GPU model used for the run (NVIDIA RTX PRO 6000 Blackwell Max-Q Workstation Edition).}
#'   \item{\code{batch_size}}{Training batch size (2 or 4); \code{NA} for many rows, including all StarDist rows.}
#'   \item{\code{patch_size}}{Patch size used during training; \code{"(1, 512, 512)"} for microSAM and \code{NA} for the other models.}
#'   \item{\code{upscale_factor}}{Image upscaling factor applied before or during training; \code{NA} for some rows.}
#'   \item{\code{trainable_parameters}}{Number of trainable model parameters (about 304.6 million for Cellpose-SAM, 93.7 million for microSAM, and 1.4 million for StarDist).}
#'   \item{\code{total_wall_clock_seconds}}{Total elapsed wall-clock time in seconds for the run.}
#'   \item{\code{epochs_ran}}{Total number of epochs completed.}
#'   \item{\code{epoch_of_best}}{Epoch at which the best performance was observed; \code{NA} in 30 rows.}
#'   \item{\code{steps_to_best}}{Number of training steps completed before the best epoch; \code{NA} in 30 rows.}
#'   \item{\code{seconds_to_best}}{Elapsed time in seconds until the best epoch was reached; \code{NA} in 30 rows.}
#'   \item{\code{peak_cpu_ram_gb}}{Peak CPU RAM usage in gigabytes across the full run.}
#'   \item{\code{peak_gpu_vram_gb}}{Peak GPU VRAM usage in gigabytes across the full run.}
#'   \item{\code{preprocess_seconds}}{Time spent preprocessing in seconds.}
#'   \item{\code{disk_burden_gb}}{Disk space attributable to the run's artifacts, in gigabytes.}
#'   \item{\code{stop_reason}}{Reason the training run stopped (\code{"f1_early_stopping"} where recorded).}
#'   \item{\code{gpu_query_note}}{How GPU memory usage was queried (for example \code{"pid_specific"}); \code{NA} for many rows.}
#' }
#'
#' @details
#' Built by \code{inst/data-raw/build_run_objs.R}. Columns that were empty for
#' every run of this object (image-rescaling and early-stopping settings such as
#' \code{rgb_to_grey}, \code{final_hw}, \code{scale_factor},
#' \code{goal_diameter}, \code{f_one_nonimprove}, \code{max_epochs},
#' \code{epoch_interval}, \code{rescale_method}, and \code{rescale_value}) and
#' the two empty inter-annotator rows have been dropped.
#'
#' @source the actual runs can be found at `python/experiments/in_lab_shell/full_img` and `python/experiments/in_lab_shell/patches`
#' computation functions at  `/python/zf_cht_cell_counter/src/zf_cht_cell_counter/utils/measure_compute.py`
"gen_comp_pw_full_img_rt_df"

#' Training runtime and compute usage for the CHT segmentation U-Net
#'
#' Per-epoch training runtime, compute usage, and run-level metadata for the
#' U-Net models that localize the caudal hematopoietic tissue (CHT), the first
#' stage of the own-method pipeline.
#'
#' @format A data frame with 126 rows and 35 variables. Each row is one training
#' epoch record, and run-level columns are repeated on every row of the run. The
#' three models are Keyence \code{cht_seg} (75 epochs), Opera Phenix
#' \code{cht_seg} (44 epochs), and Opera Phenix \code{cht_seg_large} (7 epochs).
#' \describe{
#'   \item{\code{epoch}}{Training epoch index.}
#'   \item{\code{epoch_span}}{Number of logical epochs summarized by this record (1 in every row).}
#'   \item{\code{epoch_seconds}}{Runtime in seconds for the epoch record.}
#'   \item{\code{epoch_seconds_per_logical_epoch}}{Runtime in seconds standardized per logical epoch.}
#'   \item{\code{mean_step_seconds}}{Mean runtime in seconds per training step.}
#'   \item{\code{max_step_seconds}}{Maximum runtime in seconds among training steps.}
#'   \item{\code{samples_seen}}{Total number of samples processed.}
#'   \item{\code{throughput_samples_per_sec}}{Training throughput in samples per second.}
#'   \item{\code{cpu_ram_peak_gb}}{Peak CPU RAM usage in gigabytes for the epoch record.}
#'   \item{\code{gpu_vram_peak_gb}}{Peak GPU VRAM usage in gigabytes for the epoch record.}
#'   \item{\code{method}}{Character. \code{"u_net"} in every row.}
#'   \item{\code{dataset}}{Character. Dataset the CHT model was trained on: \code{"keyence"} or \code{"chem_screen"}.}
#'   \item{\code{variant}}{Character. CHT localization model: \code{"cht_seg"} (Keyence images, and Opera Phenix images below the size cutoff) or \code{"cht_seg_large"} (oversized Opera Phenix images).}
#'   \item{\code{train_epoch_csv}}{Path to the per-epoch training metrics CSV file.}
#'   \item{\code{train_sum_json}}{Path to the run's training summary JSON file.}
#'   \item{\code{run_config_json}}{Path to the run configuration JSON file.}
#'   \item{\code{run_name}}{Unique run identifier. Opera Phenix \code{cht_seg} and \code{cht_seg_large} share one run name.}
#'   \item{\code{host}}{Compute host on which the run was executed.}
#'   \item{\code{gpu_type}}{GPU model used for the run (NVIDIA RTX PRO 6000 Blackwell Max-Q Workstation Edition).}
#'   \item{\code{batch_size}}{Training batch size: 4 for \code{cht_seg} and 2 for \code{cht_seg_large}.}
#'   \item{\code{patch_size}}{Training input size: \code{"640x640"} for Keyence and \code{"1024x1024"} for Opera Phenix.}
#'   \item{\code{upscale_factor}}{Image upscaling factor recorded for the run; 1 in every row. \code{sup_gpu_train_compute.R} overrides this by dataset (0.5 for Opera Phenix \code{cht_seg}, 1024/2998 for \code{cht_seg_large}).}
#'   \item{\code{trainable_parameters}}{Number of trainable model parameters (31,030,593 in every row).}
#'   \item{\code{total_wall_clock_seconds}}{Total elapsed wall-clock time in seconds for the run.}
#'   \item{\code{epochs_ran}}{Total number of epochs completed: 75 for Keyence \code{cht_seg}, 44 for Opera Phenix \code{cht_seg}, and 7 for \code{cht_seg_large}.}
#'   \item{\code{epoch_of_best}}{Epoch at which the best performance was observed.}
#'   \item{\code{steps_to_best}}{Number of training steps completed before the best epoch.}
#'   \item{\code{seconds_to_best}}{Elapsed time in seconds until the best epoch was reached.}
#'   \item{\code{peak_cpu_ram_gb}}{Peak CPU RAM usage in gigabytes across the full run.}
#'   \item{\code{peak_gpu_vram_gb}}{Peak GPU VRAM usage in gigabytes across the full run.}
#'   \item{\code{preprocess_seconds}}{Time spent preprocessing in seconds.}
#'   \item{\code{disk_burden_gb}}{Disk space attributable to the run's artifacts, in gigabytes.}
#'   \item{\code{stop_reason}}{Reason the training run stopped (\code{"f1_early_stopping"} in every row).}
#'   \item{\code{rgb_to_grey}}{Channel handling used to convert RGB images to grayscale (\code{"pick_red"}).}
#'   \item{\code{gpu_query_note}}{How GPU memory usage was queried (\code{"pid_specific"}).}
#' }
#'
#' @details
#' Built by \code{inst/data-raw/build_run_objs.R}. Columns that were empty in
#' every row (image-rescaling and early-stopping settings: \code{final_hw},
#' \code{scale_factor}, \code{goal_diameter}, \code{f_one_nonimprove},
#' \code{max_epochs}, \code{epoch_interval}, \code{rescale_method}, and
#' \code{rescale_value}) have been dropped.
#'
#' @source the actual runs can be found at `python/experiments/in_lab_shell/own_methods/cht_train_compute_retrain.sh`
#' computation functions at  `/python/zf_cht_cell_counter/src/zf_cht_cell_counter/utils/measure_compute.py`
"cht_seg_training_rt_df"
#' Full-image no-rescaling metrics for generalist models and inter-annotator agreement
#'
#' Per-image detection metrics (at one IoU threshold) for the generalist
#' segmentation models (Cellpose-SAM, microSAM, StarDist) run on full images
#' without rescaling to a goal diameter, plus inter-annotator ("interhuman")
#' agreement. Each row is one image evaluated under one method/dataset
#' combination. This is the "No rescaling" condition; the rescaled counterpart
#' is \code{gen_comp_pw_full_img_met_df}.
#'
#' @format A data frame with 230 rows and 24 variables, grouped below.
#'
#' Identifiers:
#' \describe{
#'   \item{\code{file}}{Character. Image file name (with extension).}
#'   \item{\code{root_name}}{Character. Image name without extension; the key used to link to \code{full_pipeline_validation_inst_metrics}, and to classify images as Keyence or Opera Phenix (Keyence names begin with \code{"runx_mcherry"}).}
#'   \item{\code{method}}{Character. \code{"cellpose_sam"}, \code{"micro_sam"}, \code{"stardist"}, or \code{"interhuman"}.}
#'   \item{\code{dataset}}{Character. Image set evaluated: \code{"keyence"} (10 images), \code{"chem_screen"} (23 images, 22 for interhuman), or \code{"combined"} (33 images, the union of the two). Interhuman rows exist only for \code{"keyence"} and \code{"chem_screen"}.}
#'   \item{\code{variant}}{Character. Input handling; \code{"full_img"} in every row.}
#'   \item{\code{train_test}}{Character. Split label from the source CSV: \code{"validation"} for StarDist and \code{"test"} for Cellpose-SAM and microSAM, although all rows are held-out evaluation images. \code{NA} for interhuman rows.}
#'   \item{\code{epoch}}{Numeric. Training epoch of the evaluated checkpoint (50 for microSAM and StarDist; for Cellpose-SAM 90 for Keyence, 130 for Opera Phenix, and 160 for combined). \code{NA} for interhuman rows.}
#'   \item{\code{threshold}}{Numeric. IoU threshold for matching predictions to annotations; 0.5 in every row.}
#' }
#'
#' Per-image detection metrics:
#' \describe{
#'   \item{\code{tp}, \code{fp}, \code{fn}}{Numeric. True-positive, false-positive, and false-negative object counts.}
#'   \item{\code{ap}}{Numeric. Precision, \eqn{TP/(TP+FP)}, and 0 when there are no predictions (\eqn{TP+FP=0}). Despite the name this is not average precision across thresholds.}
#'   \item{\code{recall}}{Numeric. \eqn{TP/(TP+FN)}.}
#'   \item{\code{f1}}{Numeric. F1 score, the harmonic mean of \code{ap} and \code{recall}; 0 when there are no true positives.}
#' }
#'
#' Interhuman-only columns (\code{NA} for model rows, 32 non-missing values each):
#' \describe{
#'   \item{\code{first_annotator_name}, \code{second_annotator_name}}{Character. Annotators compared (always \code{"konur"} and \code{"annika"}).}
#'   \item{\code{count_first_annotator}, \code{count_second_annotator}}{Numeric. Object counts from each annotator for the image.}
#'   \item{\code{precision}}{Numeric. Equal to \code{ap} in these rows.}
#'   \item{\code{iou}}{Numeric. Equal to \code{f1} in these rows.}
#' }
#'
#' Provenance, for internal reference:
#' \describe{
#'   \item{\code{inst_df_csv}}{Character. Path of the per-image metrics CSV each row was read from, on network storage; recorded for traceability.}
#'   \item{\code{run_config_json}}{Character. Path of the run configuration JSON for the run (\code{NA} for interhuman rows).}
#'   \item{\code{overlap_path}}{Character. Path of the stitched overlay PNG for the image (\code{NA} when no overlay directory was found: the 32 interhuman rows and the 33 microSAM \code{"combined"} rows). Built with the home directory of whoever ran the build script, so the prefix is machine- and user-specific and the files are not part of this package.}
#'   \item{\code{overlap_exists}}{Logical. Whether the file at \code{overlap_path} existed when the object was built.}
#' }
#'
#' @details
#' Built by \code{inst/data-raw/build_run_objs.R}. Without rescaling, StarDist
#' and microSAM produced no predictions for nearly every image in this object
#' (all 66 StarDist rows and 64 of 66 microSAM rows have \eqn{TP+FP=0}), so
#' their \code{f1} is 0 in those rows; only Cellpose-SAM produces non-zero F1
#' scores. Interhuman rows give the human-agreement reference used in the figures.
#'
#' @source the actual runs can be found at `python/experiments/in_lab_shell/full_img` under all the `ns` runs
#' computation functions at  `/python/zf_cht_cell_counter/src/zf_cht_cell_counter/eval/instance_compare.py`
#' \code{create_metrics_plot() in dzfcht.cellcounter.datapkg} for summary plotting and score aggregation logic.
#'
"full_img_ns_met_df"

#' Per-image metrics for generalist models and inter-annotator agreement
#'
#' Per-image detection metrics (at one IoU threshold) for the generalist
#' segmentation models (Cellpose-SAM, microSAM, StarDist) evaluated with each
#' input-handling variant, plus inter-annotator ("interhuman") agreement on the
#' full-image variant. Each row is one image evaluated under one
#' method/variant/dataset combination.
#'
#' @format A data frame with 626 rows and 24 variables, grouped below.
#'
#' Identifiers:
#' \describe{
#'   \item{\code{file}}{Character. Image file name (with extension).}
#'   \item{\code{root_name}}{Character. Image name without extension; the key used to link to \code{full_img_ns_met_df} and \code{full_pipeline_validation_inst_metrics}.}
#'   \item{\code{method}}{Character. \code{"cellpose_sam"}, \code{"micro_sam"}, \code{"stardist"}, or \code{"interhuman"}.}
#'   \item{\code{dataset}}{Character. Image set evaluated: \code{"keyence"} (10 images), \code{"chem_screen"} (23 images, 22 for interhuman), or \code{"combined"} (33 images, the union of the two, run through a model trained or evaluated on both).}
#'   \item{\code{variant}}{Character. Input handling: \code{"full_img"} (full image, rescaled), \code{"cht"} (cropped to the caudal hematopoietic tissue), or \code{"patchwise"} (cropped and tiled into patches). Interhuman rows are all \code{"full_img"}.}
#'   \item{\code{train_test}}{Character. Split label from the source CSV: \code{"test"} or \code{"validation"} for \code{"full_img"} and \code{"cht"} rows, \code{"train"} for \code{"patchwise"} rows. The stitching evaluator hard-codes this label with \code{epoch = 0}; these rows evaluate held-out \code{validation} images (the independent test partition), not training patches. \code{NA} for interhuman rows.}
#'   \item{\code{epoch}}{Numeric. Epoch metadata from the source evaluator. For stitched patchwise rows, 0 is hard-coded and does not identify the checkpoint epoch; recover that from the run configuration/checkpoint. \code{NA} for interhuman rows.}
#'   \item{\code{threshold}}{Numeric. IoU threshold for matching predictions to annotations; 0.5 in every row.}
#' }
#'
#' Per-image detection metrics:
#' \describe{
#'   \item{\code{tp}, \code{fp}, \code{fn}}{Numeric. True-positive, false-positive, and false-negative object counts.}
#'   \item{\code{ap}}{Numeric. Precision, \eqn{TP/(TP+FP)}, wherever defined. Despite the name this is not average precision across thresholds.}
#'   \item{\code{recall}}{Numeric. \eqn{TP/(TP+FN)}.}
#'   \item{\code{f1}}{Numeric. F1 score, the harmonic mean of \code{ap} and \code{recall}.}
#' }
#'
#' Interhuman-only columns (\code{NA} for model rows, 32 non-missing values each):
#' \describe{
#'   \item{\code{first_annotator_name}, \code{second_annotator_name}}{Character. Annotators compared (always \code{"konur"} and \code{"annika"}).}
#'   \item{\code{count_first_annotator}, \code{count_second_annotator}}{Numeric. Object counts from each annotator for the image.}
#'   \item{\code{precision}}{Numeric. Equal to \code{ap} in these rows.}
#'   \item{\code{iou}}{Numeric. Equal to \code{f1} in these rows.}
#' }
#'
#' Provenance, for internal reference:
#' \describe{
#'   \item{\code{inst_df_csv}}{Character. Path of the per-image metrics CSV each row was read from, on network storage; recorded for traceability.}
#'   \item{\code{run_config_json}}{Character. Path of the run configuration JSON for the run (\code{NA} for interhuman rows).}
#'   \item{\code{overlap_path}}{Character. Path of the stitched overlay PNG for the image (\code{NA} when no overlay directory was found, 174 rows). Built with the home directory of whoever ran the build script, so the prefix is machine- and user-specific and the files are not part of this package.}
#'   \item{\code{overlap_exists}}{Logical. Whether the file at \code{overlap_path} existed when the object was built.}
#' }
#'
#' @details
#' Built by \code{inst/data-raw/build_run_objs.R}. The \code{full_img} rows with
#' rescaling correspond to the "Diameter normalized" condition and are paired
#' with \code{full_img_ns_met_df} (no rescaling) in the rescaling comparison
#' figure. The \code{cht} and \code{patchwise} variants are used in the
#' across-variant comparisons. Interhuman rows appear only for \code{"keyence"}
#' and \code{"chem_screen"}.
#'
#' @source the actual runs can be found at `python/experiments/in_lab_shell/full_img` and `python/experiments/in_lab_shell/patches`
#' computation functions at  `/python/zf_cht_cell_counter/src/zf_cht_cell_counter/eval/instance_compare.py`
#' \code{create_metrics_plot() in dzfcht.cellcounter.datapkg} for summary plotting and score aggregation logic.
#'
"gen_comp_pw_full_img_met_df"

#' CHT segmentation model validation scores
#'
#' Per-image validation scores for the chosen CHT (caudal hematopoietic tissue)
#' segmentation models, the first stage of the own-method pipeline, with their group
#' means. There is one model for Keyence images and, for Opera Phenix images, one
#' model for images at or below the size cutoff and one for oversized images.
#'
#' @format A named list with two tibbles:
#' \describe{
#'   \item{\code{data}}{A tibble with 66 rows and 10 variables: one row per validation image and metric (33 images x 2 metrics). The images are 10 Keyence, 20 Opera Phenix at or below the cutoff, and 3 oversized Opera Phenix.
#'     \describe{
#'       \item{\code{image}}{Character. Validation image file name.}
#'       \item{\code{best_threshold}}{Numeric. Probability threshold selected as best for the CHT model: 0.7 for Keyence and 0.85 for both Opera Phenix splits.}
#'       \item{\code{metric}}{Character. Per-image score: \code{"cell_detected_frac"} (fraction of HSPCs that fall inside the predicted CHT) or \code{"single_dice"} (Dice coefficient of the predicted CHT).}
#'       \item{\code{value}}{Numeric. Score for the image and metric.}
#'       \item{\code{dataset}}{Factor. Image group the model was validated on: \code{"Keyence"}, \code{"Chem Screen"} (Opera Phenix images at or below the size cutoff), or \code{"Oversized\\nChem Screen"} (Opera Phenix images above the cutoff). Figures label \code{"Chem Screen"} as Opera Phenix.}
#'       \item{\code{method}}{Factor. Model key: \code{"keyence"}, \code{"chem_screen"}, or \code{"chem_screen_large"}, matching \code{dataset}; its levels are the names of the package's method color map.}
#'       \item{\code{n_train}}{Integer. Number of training images for the model: 84 for Keyence, 158 for Opera Phenix, and 23 for the oversized Opera Phenix model.}
#'       \item{\code{source_csv}}{Character. Path of the per-image metrics CSV each row was read from, on network storage with a user-specific home-directory prefix; internal reference.}
#'       \item{\code{source_json}}{Character. Path of the run configuration JSON used to count training images, with the same prefix; internal reference.}
#'       \item{\code{dataset_label}}{Factor. Plot label combining the dataset and its training-set size, for example \code{"Keyence\\n(n=84)"}.}
#'     }
#'   }
#'   \item{\code{mean_data}}{A tibble with 6 rows and 9 variables: one row per model and metric, summarizing \code{data}.
#'     \describe{
#'       \item{\code{metric}}{Character. Score being summarized, as in \code{data}.}
#'       \item{\code{dataset}}{Factor. Image group, as in \code{data}.}
#'       \item{\code{dataset_label}}{Factor. Plot label with the training-set size, as in \code{data}.}
#'       \item{\code{method}}{Factor. Model key, as in \code{data}.}
#'       \item{\code{n_train}}{Integer. Number of training images for the model.}
#'       \item{\code{mean_value}}{Numeric. Mean of \code{value} across the validation images in the group.}
#'       \item{\code{sd_value}}{Numeric. Standard deviation of \code{value} across the validation images in the group.}
#'       \item{\code{ymin}}{Numeric. \code{mean_value - sd_value}, floored at 0.}
#'       \item{\code{ymax}}{Numeric. \code{mean_value + sd_value}, capped at 1.}
#'     }
#'   }
#' }
#'
#' @details
#' Built by \code{inst/data-raw/load_cht_data.R}. The Opera Phenix models are the
#' 2048 pixel cutoff run (\code{chem_screen_cht__combo_007}, 04_07_2026), so the Opera
#' Phenix scores equal the 2048 row of \code{cs_cutoff_metrics}. Hyperparameters were
#' chosen from the training sweep by average F1 per image domain.
#'
#' @source `/python/experiments/in_lab_shell/own_methods/aug_lr_rgb_cht.sh` iterative
#' call to run training with many different hyperperameters -- best chosen for this
#' by average F1 per image domain
#'
"chosen_cht_model_val_data"

#' @title Runtime and Training Summary Across Own Method HSPC Training Experiments
#' @description
#' Per-epoch runtime and resource measurements for 46 retained HSPC U-Net
#' training runs: 24 augmentation/preprocessing runs, 10 weighted-BCE runs,
#' and 12 alternative-loss runs. Dataset totals are 26 Keyence, 12 Opera
#' Phenix (\code{chem_screen}), and 8 combined runs. Each run is identified
#' by \code{best_json_path}; the 2011 rows are epoch records, not separate runs.
#'
#' Configurations are in the \code{zf_cht_cell_counter_project} repository at
#' \code{python/experiments/training/configs/hspc/<dataset>/id_sweep_train/specs/}:
#' \code{aug_rgb_sweep.json}, \code{weighted_bce_fxn_hspc.json}, and
#' \code{other_fxn_hspc.json}, respectively. Replace \code{<dataset>} with
#' \code{keyence}, \code{chem_screen}, or \code{combined}. See
#' \code{own_hspc_metrics_all} for the grids, output folders, and the six
#' planned weighted-BCE configurations that the experiment author did not run.
#'
#' @format A data frame with 2011 rows and 72 variables. Each row is one training
#' epoch record, and run-level columns are repeated on every row of the run. There
#' are 46 run records identified by distinct \code{best_json_path} values:
#' Keyence 26 (1350 rows), Opera Phenix 12 (348 rows), combined 8 (313 rows).
#' Counts use the same run key as \code{own_hspc_metrics_all}; a run-name label
#' or source group is not a unique run identifier. There are 4 loss functions (\code{weighted_bce},
#' \code{soft_dice}, \code{tversky}, \code{dice_bce}). \code{variant} is
#' \code{"own_method"} in every row, \code{stop_reason} is \code{"f1_early_stopping"},
#' and patch sizes are \code{"64x64"} (Keyence) or \code{"128x128"} (Opera Phenix and
#' combined). \code{epoch_of_best}, \code{steps_to_best}, and \code{seconds_to_best}
#' are \code{NA} in 30 rows, and \code{gpu_query_note} in 692 rows.
#'
#' \describe{
#'   \item{\code{source_group}}{Ingestion group combining dataset (\code{key}, \code{cs}, \code{cbd}) and sweep family (\code{aug}, \code{wbc}, \code{other}). See \code{own_hspc_metrics_all} for folder mappings, configured parameters and retained-run counts.}
#'   \item{\code{epoch}}{integer epoch index represented by the row for epoch-level records.}
#'   \item{\code{epoch_span}}{integer number of logical epochs covered by a summarized epoch record.}
#'   \item{\code{epoch_seconds}}{double elapsed wall-clock seconds for the epoch record.}
#'   \item{\code{epoch_seconds_per_logical_epoch}}{double epoch runtime normalized by \code{epoch_span}.}
#'   \item{\code{mean_step_seconds}}{double mean time per optimization step during the epoch.}
#'   \item{\code{max_step_seconds}}{double maximum observed step time during the epoch.}
#'   \item{\code{samples_seen}}{integer number of samples processed in the epoch summary.}
#'   \item{\code{throughput_samples_per_sec}}{double estimated throughput in samples per second.}
#'   \item{\code{cpu_ram_peak_gb}}{double peak CPU RAM usage in GB during the epoch tracker window.}
#'   \item{\code{gpu_vram_peak_gb}}{double peak GPU VRAM usage in GB during the epoch tracker window.}
#'   \item{\code{gpu_query_note}}{character note about GPU memory query availability or fallback behavior.}
#'   \item{\code{epoch_metrics_csv_path}}{character path to the CSV file containing per-epoch runtime metrics.}
#'   \item{\code{run_name}}{character unique run identifier/name.}
#'   \item{\code{host}}{character machine or host where training was executed.}
#'   \item{\code{gpu_type}}{character GPU model used for the run.}
#'   \item{\code{batch_size}}{integer mini-batch size used in training.}
#'   \item{\code{patch_size}}{character input patch or tile size configuration.}
#'   \item{\code{upscale_factor}}{double image scaling factor applied before or during training.}
#'   \item{\code{trainable_parameters}}{integer count of trainable model parameters.}
#'   \item{\code{total_wall_clock_seconds}}{double total training runtime in seconds.}
#'   \item{\code{epochs_ran}}{integer number of epochs actually executed.}
#'   \item{\code{epoch_of_best}}{integer epoch at which best validation/test criterion was achieved.}
#'   \item{\code{steps_to_best}}{integer cumulative optimization steps completed when best model was reached.}
#'   \item{\code{seconds_to_best}}{double wall-clock seconds elapsed until the best epoch/model checkpoint.}
#'   \item{\code{peak_cpu_ram_gb}}{double run-level peak CPU RAM usage in GB.}
#'   \item{\code{peak_gpu_vram_gb}}{double run-level peak GPU VRAM usage in GB.}
#'   \item{\code{preprocess_seconds}}{double preprocessing duration in seconds before training/evaluation.}
#'   \item{\code{disk_burden_gb}}{double approximate on-disk footprint in GB attributable to run artifacts.}
#'   \item{\code{stop_reason}}{character reason training ended (for example, completed epochs or early stopping).}
#'   \item{\code{training_summary_json_path}}{character path to the run-level training summary JSON.}
#'   \item{\code{date}}{character run date string recorded in metadata.}
#'   \item{\code{time}}{character run time string recorded in metadata.}
#'   \item{\code{mach_date_time}}{character machine-readable datetime stamp for the run.}
#'   \item{\code{user}}{character user or account associated with the run.}
#'   \item{\code{dataset_source}}{character upstream dataset source identifier.}
#'   \item{\code{train_size}}{double number of matched training input/mask file pairs before augmentation (HSPC patches), computed as dataset length divided by augmentation multiplier.}
#'   \item{\code{test_size}}{integer number of test/validation samples used for evaluation.}
#'   \item{\code{mask_suffix}}{character mask filename suffix convention used for labels.}
#'   \item{\code{train_dim}}{integer target input side length in pixels (64 for Keyence, 128 for Opera Phenix and combined); not the number of spatial axes.}
#'   \item{\code{aug_type}}{character augmentation recipe/type used to create training variants.}
#'   \item{\code{rgb_to_grey}}{character/flag indicating whether RGB channels were converted to grayscale.}
#'   \item{\code{train_aug_multiply}}{integer augmentation multiplier applied to each training image.}
#'   \item{\code{learning_rate}}{double optimizer learning rate.}
#'   \item{\code{epochs}}{integer configured maximum number of training epochs.}
#'   \item{\code{epochs_completed}}{integer number of epochs completed before stopping.}
#'   \item{\code{fract_cell_threshold}}{Legacy unitless cell/CHT overlap-fraction argument, recorded but unused by the inspected trainer; not a training-sample filter. See \code{unet_training_hyperparams_df}.}
#'   \item{\code{needs_interpol}}{Legacy interpolation flag recorded by the trainer; unused in the inspected training loop. Actual resizing is controlled by dataset transforms.}
#'   \item{\code{mask_type}}{character mask representation type used for supervision.}
#'   \item{\code{weighted_BCEWithLogitsLoss}}{logical whether weighted BCE-with-logits loss was enabled.}
#'   \item{\code{loss_function}}{character primary training loss function name.}
#'   \item{\code{loss_cht_only}}{logical whether loss was restricted to CHT-only regions/classes.}
#'   \item{\code{loss_weightmap_use}}{logical whether pixel-wise weight maps were used in loss computation.}
#'   \item{\code{optimizer}}{character optimizer algorithm (for example, AdamW/SGD).}
#'   \item{\code{number_non_improve}}{integer patience-like count of allowed non-improving epochs.}
#'   \item{\code{final_train_loss}}{double final recorded training loss.}
#'   \item{\code{final_test_loss}}{double final recorded test/validation loss.}
#'   \item{\code{final_train_dice}}{double final recorded training Dice score.}
#'   \item{\code{final_test_dice}}{double final recorded test/validation Dice score.}
#'   \item{\code{best_test_loss}}{double best (minimum) test/validation loss observed.}
#'   \item{\code{best_score}}{double best selection score (typically threshold-optimized metric).}
#'   \item{\code{best_threshold}}{double probability/cell threshold selected as best on validation data.}
#'   \item{\code{model_path}}{character path to the final saved model checkpoint/artifact.}
#'   \item{\code{best_model_path}}{character path to the best-model checkpoint/artifact.}
#'   \item{\code{metric_csv}}{character path to per-epoch or per-run scalar metric CSV output.}
#'   \item{\code{ap_metrics_csv}}{character path to average-precision metrics CSV output.}
#'   \item{\code{med_cell_area}}{double median cell area statistic used by thresholding/weighting utilities.}
#'   \item{\code{ninety_five_perc_area}}{double 95th-percentile cell area statistic.}
#'   \item{\code{best_json_path}}{character path to JSON file storing best-threshold or best-score metadata.}
#'   \item{\code{variant}}{character experiment variant label (for architecture/training condition).}
#'   \item{\code{dataset}}{character dataset split or dataset family label used for the run.}
#'   \item{\code{weight_mode}}{character weight-map scaling mode (for example, sqrt, three_quarter_root, linear).}
#' }
#'
#' @source the function to sweep many different training params `zf_cht_cell_counter_project/python/zf_cht_cell_counter/src/zf_cht_cell_counter/cli/sweep_train_splits.py`
#' for the configs :`zf_cht_cell_counter_project/python/experiments/training/configs`
#'
#' \code{own_hspc_runtime_all}
"own_hspc_runtime_all"

#' @title Per-epoch training metrics for own-method HSPC segmentation experiments
#' @description Training and validation loss and Dice for every epoch of the
#' own-method (U-Net) HSPC segmentation training runs, with each run's settings and
#' best-model summary repeated on every row. The 46 runs comprise 24
#' augmentation/preprocessing runs, 10 weighted-BCE runs, and 12 alternative-loss
#' runs. The configuration directory, grid parameters and output-folder mapping
#' are given in Details below.
#'
#' @format A data frame with 2011 rows and 49 variables. Each row is one training
#' epoch of one run. There are 46 retained run records, identified by \code{best_json_path}: Keyence
#' (26 runs, 1350 rows), Opera Phenix (\code{"chem_screen"}, 12 runs, 348 rows), and
#' combined (8 runs, 313 rows). The same runs and row counts appear in
#' \code{own_hspc_runtime_all}.
#' \describe{
#'   \item{\code{source_group}}{Identifier for the experiment batch or grouping used when aggregating runs. Nine ingestion groups defined in \code{add_in_hspc_runs.R}: \code{key_}, \code{cs_}, or \code{cbd_} denotes Keyence, Opera Phenix, or combined; \code{aug}, \code{other}, and \code{wbc} select the augmentation, other-loss, and weighted-BCE sweep directories. These groups can contain multiple runs.}
#'   \item{\code{epochs_list}}{Epoch index for a metric row within a run (1-based training epoch counter); up to 141 for Keyence, 45 for Opera Phenix, and 106 for combined.}
#'   \item{\code{train_loss}}{Training loss value recorded at the corresponding epoch.}
#'   \item{\code{test_loss}}{Test/holdout loss value recorded at the corresponding epoch.}
#'   \item{\code{train_dc}}{Training DICE coefficient recorded at the corresponding epoch.}
#'   \item{\code{test_dc}}{Test/holdout DICE coefficient recorded at the corresponding epoch.}
#'   \item{\code{metrics_csv_path}}{Filesystem path to the per-epoch loss/DICE metrics CSV used as a source. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{date}}{Run date stamp saved at training time (month/day/year string).}
#'   \item{\code{time}}{Run time stamp saved at training time (HH:MM:SS).}
#'   \item{\code{mach_date_time}}{Machine-readable datetime for the run (ISO-like timestamp).}
#'   \item{\code{user}}{System username that launched the training run.}
#'   \item{\code{dataset_source}}{Root directory of the dataset split used for training/testing. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{train_size}}{Number of matched training patch/mask file pairs before augmentation expansion; not source-image count.}
#'   \item{\code{test_size}}{Number of matched tuning patch/mask file pairs in the training run split; not independent test images.}
#'   \item{\code{mask_suffix}}{Filename suffix/pattern used to identify segmentation masks.}
#'   \item{\code{train_dim}}{Model training patch/image dimension used for resizing/interpolation: 64 for Keyence and 128 for Opera Phenix and combined.}
#'   \item{\code{aug_type}}{Augmentation preset applied to training images: \code{"original"}, \code{"hspcs"}, or \code{"normalize_original"}.}
#'   \item{\code{rgb_to_grey}}{Channel conversion mode used to convert RGB inputs to grayscale representation; \code{"pick_red"} in every row.}
#'   \item{\code{train_aug_multiply}}{Augmentation multiplier controlling synthetic training sample expansion (3 or 5).}
#'   \item{\code{batch_size}}{Mini-batch size used by the optimizer (16 or 32).}
#'   \item{\code{learning_rate}}{Learning rate used for model optimization (1e-4, 5e-4, or 1e-3).}
#'   \item{\code{epochs}}{Requested maximum number of training epochs.}
#'   \item{\code{epochs_completed}}{Actual number of epochs completed (can be less than \code{epochs} due to early stopping).}
#'   \item{\code{fract_cell_threshold}}{Legacy unitless cell/CHT overlap-fraction argument, recorded but unused by the inspected trainer; not a training-sample filter. See \code{unet_training_hyperparams_df}.}
#'   \item{\code{needs_interpol}}{Legacy interpolation flag recorded by the trainer; unused in the inspected training loop. Actual resizing is controlled by dataset transforms.}
#'   \item{\code{mask_type}}{Segmentation target type; \code{"hspc"} in every row.}
#'   \item{\code{weighted_BCEWithLogitsLoss}}{Whether positive-class weighting was enabled for BCEWithLogits loss.}
#'   \item{\code{loss_function}}{Primary loss function name used for training: \code{"tversky"}, \code{"soft_dice"}, \code{"weighted_bce"}, or \code{"dice_bce"}.}
#'   \item{\code{loss_cht_only}}{Whether loss computation was constrained to the CHT region of interest.}
#'   \item{\code{loss_weightmap_use}}{Whether pixel-wise weight maps were applied during loss computation.}
#'   \item{\code{optimizer}}{Optimizer algorithm used for parameter updates; \code{"AdamW"} in every row.}
#'   \item{\code{number_non_improve}}{Early-stopping patience: number of non-improving epochs tolerated before stopping.}
#'   \item{\code{final_train_loss}}{Final training loss at the last completed epoch.}
#'   \item{\code{final_test_loss}}{Final test loss at the last completed epoch.}
#'   \item{\code{final_train_dice}}{Final training DICE score at the last completed epoch.}
#'   \item{\code{final_test_dice}}{Final test DICE score at the last completed epoch.}
#'   \item{\code{best_test_loss}}{Best (minimum) test loss observed across the run.}
#'   \item{\code{best_score}}{Best threshold-selection score for the run (F1 for HSPC workflows).}
#'   \item{\code{best_threshold}}{Probability threshold that achieved \code{best_score}.}
#'   \item{\code{model_path}}{Filesystem path to the final saved model checkpoint for the run. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{best_model_path}}{Filesystem path to the best-performing checkpoint selected during training. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{metric_csv}}{Filesystem path to the exported per-epoch metrics CSV for the run. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{ap_metrics_csv}}{Filesystem path to exported AP/precision-recall metrics (when available). Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{med_cell_area}}{Median segmented cell area estimated from training data masks.}
#'   \item{\code{ninety_five_perc_area}}{95th percentile of segmented cell area estimated from training data masks.}
#'   \item{\code{best_json_path}}{Filesystem path to the JSON sidecar summarizing best-model run metadata. Internal reference: an absolute path with a user-specific prefix.}
#'   \item{\code{variant}}{Experiment variant label; \code{"own_method"} in every row.}
#'   \item{\code{dataset}}{Dataset identifier: \code{"keyence"}, \code{"chem_screen"} (Opera Phenix), or \code{"combined"}.}
#'   \item{\code{weight_mode}}{Positive-class weighting transform mode; \code{"sqrt"} in every row.}
#' }
#' @details
#' The HSPC inventory contains 46 retained runs across three datasets.
#' Counts below are in Keyence / chem_screen / combined order:
#' \itemize{
#'   \item Augmentation sweep (\code{*_aug}): 12 / 8 / 4.
#'   \item Weighted-BCE sweep (\code{*_wbc}): 8 / 1 / 1.
#'   \item Other-loss sweep (\code{*_other}): 6 / 3 / 3.
#' }
#' These are individual run records, not replicate seeds. Eight is the
#' combined-dataset subtotal, not the overall total.
#'
#' The augmentation sweep varies augmentation type, learning rate, and
#' number of augmentations per image. The weighted-BCE sweep varies learning rate,
#' \code{loss_cht_only}, and \code{loss_weightmap_use}. The other-loss sweep
#' compares \code{soft_dice}, \code{tversky}, and \code{dice_bce} across
#' learning rates. \code{cht_final_dim} specifies geometry, not a sweep axis.
#'
#' The specs define 52 configurations, but six weighted-BCE configurations
#' were not run: three each for chem_screen and combined.
#' Combined training summary for HSPC experiments generated from per-run JSON and metric CSV outputs, by
#' \code{inst/data-raw/add_in_hspc_runs.R}. The \code{user}, \code{date}, \code{time}, and
#' \code{mach_date_time} columns are run metadata. The loss-function comparison figure uses the
#' runs with learning rate 5e-4, \code{aug_type = "original"}, and \code{rgb_to_grey = "pick_red"},
#' keeping the run with the highest test Dice for each dataset and loss function.
#' @source the function to sweep many different training params
#' \code{zf_cht_cell_counter_project/python/zf_cht_cell_counter/src/zf_cht_cell_counter/cli/sweep_train_splits.py}
#' for the configs : \code{zf_cht_cell_counter_project/python/experiments/training/configs}
"own_hspc_metrics_all"

#' @title Own-method HSPC validation metrics per run, image, threshold and post-processing
#' @format A data frame with 33480 rows and 54 variables, one row per run x validation image x probability threshold x post-processing type:
#' \describe{
#'   \item{\code{source_group}}{Sweep the run belongs to: \code{key_}, \code{cs_} or \code{cbd_} (Keyence, chem_screen, combined) followed by \code{aug} (augmentation sweep), \code{wbc} (weighted-BCE sweep) or \code{other} (Tversky, Dice and Dice+BCE losses).}
#'   \item{\code{file}}{Held-out validation image name (10 Keyence, 23 chem_screen or 33 combined images per run).}
#'   \item{\code{threshold}}{Probability threshold (15 values from 0.20 to 0.90) applied to the model output to make the predicted mask for this row; every run, image and \code{inst_seg_type} has one row per value. Not an IoU threshold.}
#'   \item{\code{cellprob_threshold}}{Probability threshold selected for the run on the tuning set. Constant within a run and equal to \code{best_threshold} (0.25 to 0.80 across runs). Compare with \code{threshold} to find the rows at the tuned value.}
#'   \item{\code{epoch}}{Legacy value hard-coded by \code{assemble_probs_per_dir()} when calling \code{compare_instance_seg()}; always 0 here, not the checkpoint training epoch.}
#'   \item{\code{inst_seg_type}}{Post-processing used to turn the thresholded probability map into instances: \code{connected_comp}, \code{fps} or \code{watershed_min_4}.}
#'   \item{\code{train_test}}{Legacy label hard-coded as "train" by the stitching evaluator. These rows use held-out \code{validation} images, the independent test partition; \code{test} in the training metadata instead denotes the tuning partition. The original label is retained for source-CSV traceability.}
#'   \item{\code{ap}}{Per-image \code{tp / (tp + fp + fn)} (not average precision), rounded in the source CSVs.}
#'   \item{\code{tp}}{True-positive instance count at the stated threshold configuration.}
#'   \item{\code{fp}}{False-positive instance count at the stated threshold configuration.}
#'   \item{\code{fn}}{False-negative instance count at the stated threshold configuration.}
#'   \item{\code{validation_csv_path}}{Path to the per-image instance-metrics CSV this row was read from (machine-specific home-directory prefix; internal reference).}
#'   \item{\code{date}}{Training date stamp as an \code{MMDDYYYY} string (four values, 04092026 to 04152026).}
#'   \item{\code{time}}{Run time stamp saved at training time (HH:MM:SS).}
#'   \item{\code{mach_date_time}}{Machine-readable datetime for the run (ISO-like timestamp).}
#'   \item{\code{user}}{System username that launched the run (constant, \code{vesc06}).}
#'   \item{\code{dataset_source}}{Directory of the patch-level train/test split used for training (\code{shared_splits/<dataset>/patches}; machine-specific prefix).}
#'   \item{\code{train_size}}{Number of matched training patch/mask file pairs before augmentation, saved as dataset length divided by augmentation multiplier (1092, 2534 or 3122 for Keyence, chem_screen and combined).}
#'   \item{\code{test_size}}{Number of tuning items recorded at training time (130, 322 or 392 for Keyence, chem_screen and combined); not the number of validation images in \code{file}.}
#'   \item{\code{mask_suffix}}{Filename suffix/pattern used to identify segmentation masks.}
#'   \item{\code{train_dim}}{Model training patch/image dimension used for resizing/interpolation.}
#'   \item{\code{aug_type}}{Augmentation preset applied to training images.}
#'   \item{\code{rgb_to_grey}}{Channel conversion mode used to convert RGB inputs to grayscale representation.}
#'   \item{\code{train_aug_multiply}}{Augmentation multiplier controlling synthetic training sample expansion.}
#'   \item{\code{batch_size}}{Mini-batch size used by the optimizer.}
#'   \item{\code{learning_rate}}{Learning rate used for model optimization.}
#'   \item{\code{epochs}}{Requested maximum number of training epochs (120 or 200).}
#'   \item{\code{epochs_completed}}{Epochs actually run; every run stopped early (10 to 141).}
#'   \item{\code{fract_cell_threshold}}{Legacy unitless cell/CHT overlap-fraction argument, recorded but unused by the inspected trainer; not a training-sample filter. See \code{unet_training_hyperparams_df}.}
#'   \item{\code{needs_interpol}}{Legacy interpolation flag recorded by the trainer; unused in the inspected training loop. Actual resizing is controlled by dataset transforms.}
#'   \item{\code{mask_type}}{Segmentation target type, e.g. HSPC instance mask vs tail mask workflow.}
#'   \item{\code{weighted_BCEWithLogitsLoss}}{Whether positive-class weighting was enabled for BCEWithLogits loss.}
#'   \item{\code{loss_function}}{Primary loss function name used for training.}
#'   \item{\code{loss_cht_only}}{Whether loss computation was constrained to the CHT region of interest.}
#'   \item{\code{loss_weightmap_use}}{Whether pixel-wise weight maps were applied during loss computation.}
#'   \item{\code{optimizer}}{Optimizer algorithm used for parameter updates (for example \code{AdamW}).}
#'   \item{\code{number_non_improve}}{Early-stopping patience: number of non-improving epochs tolerated before stopping.}
#'   \item{\code{final_train_loss}}{Final training loss at the last completed epoch.}
#'   \item{\code{final_test_loss}}{Final test loss at the last completed epoch.}
#'   \item{\code{final_train_dice}}{Final training DICE score at the last completed epoch.}
#'   \item{\code{final_test_dice}}{Final test DICE score at the last completed epoch.}
#'   \item{\code{best_test_loss}}{Best (minimum) test loss observed across the run.}
#'   \item{\code{best_score}}{Tuning-set F1 at \code{best_threshold} for the run.}
#'   \item{\code{best_threshold}}{Probability threshold with the best tuning-set score; equals \code{cellprob_threshold}.}
#'   \item{\code{model_path}}{Filesystem path to the final saved model checkpoint for the run.}
#'   \item{\code{best_model_path}}{Filesystem path to the best-performing checkpoint selected during training.}
#'   \item{\code{metric_csv}}{Filesystem path to the exported per-epoch loss/DICE metrics CSV for the run.}
#'   \item{\code{ap_metrics_csv}}{Filesystem path to exported AP/precision-recall metrics (when available).}
#'   \item{\code{med_cell_area}}{Median segmented cell area estimated from training data masks.}
#'   \item{\code{ninety_five_perc_area}}{95th percentile of segmented cell area estimated from training data masks.}
#'   \item{\code{best_json_path}}{Filesystem path to the JSON sidecar summarizing best-model run metadata.}
#'   \item{\code{variant}}{Always \code{own_method} (the in-lab U-Net).}
#'   \item{\code{dataset}}{Dataset the run was trained on and evaluated for: \code{keyence}, \code{chem_screen} (Opera Phenix) or \code{combined}.}
#'   \item{\code{weight_mode}}{Positive-class weighting transform; always \code{sqrt} in this object.}
#' }
#' @details 44 U-Net training runs (26 Keyence, 11 chem_screen, 7 combined) from the
#'   augmentation, weighted-BCE and alternative-loss sweeps, each evaluated on its
#'   dataset's held-out images with 15 probability thresholds and 3 post-processing
#'   types (150, 345 and 495 rows per type and run). Swept settings: learning rate
#'   (1e-4, 5e-4, 1e-3), batch size (16, 32), \code{train_dim} (64, 128),
#'   \code{train_aug_multiply} (3, 5), epochs (120, 200) and early-stopping patience
#'   (10, 20). Constant columns: \code{epoch}, \code{train_test}, \code{user},
#'   \code{mask_suffix}, \code{rgb_to_grey}, \code{fract_cell_threshold},
#'   \code{needs_interpol}, \code{mask_type}, \code{weighted_BCEWithLogitsLoss},
#'   \code{optimizer}, \code{variant} and \code{weight_mode}. The best run per
#'   dataset is the one with the highest mean per-image F1 at \code{inst_seg_type == "fps"}
#'   and \code{threshold} 0.5 (see \code{best_current_own_runs}). Path columns carry a
#'   machine-specific home-directory prefix and are internal references.
#' @source the function to sweep many different training params
#' \code{zf_cht_cell_counter_project/python/zf_cht_cell_counter/src/zf_cht_cell_counter/cli/sweep_train_splits.py}
#' for the configs : \code{zf_cht_cell_counter_project/python/experiments/training/configs}
"own_hspc_validation_all"


#' @title Instance segmentation strategies compared after resizing to a 15-px goal diameter
#' @description Per-image F1 of three instance-construction strategies (Cellpose, connected components, watershed) on Keyence and Opera Phenix images that were resized so the goal cell diameter is 15 px, with paired tests and summaries. Compared with \code{inst_comparision_obj_upd_uw_loading} (original scale) in the goal-diameter figure.
#' @format A named list of 11 elements. All tables are tibbles. Covers 104 Keyence and 227 Opera Phenix images (331 in total); one parameter combination was run.
#' \describe{
#'   \item{\code{inputs}}{List of the arguments used to build the object: \code{filepaths} (the per-dataset metric CSVs, \code{keyence_goaldiam15_comp_inst_seg_AI_Manuscript_Images_060226.csv} and \code{chem_screen_goaldiam15_comp_inst_seg_AI_Manuscript_Images_060226.csv}), \code{img_types}, \code{instance_types} (\code{"cc"}, \code{"recop"}, \code{"fps"}), \code{file_col} (\code{"file"}) and \code{threshold_keep} (0.5).}
#'   \item{\code{inst_met}}{993 rows, one per image, instance strategy and parameter combination at IoU threshold 0.5, reshaped from the CSVs. Columns: \code{file} (image root name), \code{threshold}, \code{ap} (\eqn{TP/(TP+FP+FN)}, not precision), \code{tp}, \code{fp}, \code{fn}, \code{improvement_ap_watershed_minus} and \code{improvement_ap_fps_minus} (filled only for \code{cc} rows, NA otherwise; carried over from the CSVs and not used downstream), the five parameters \code{rgb_to_grey}, \code{aug_type}, \code{thr_relative}, \code{minsize_frac_area} and \code{min_distance_frac_radius}, \code{img_type}, \code{inst_type}, \code{recall} (\eqn{TP/(TP+FN)}) and \code{f1} (\eqn{2TP/(2TP+FP+FN)}; NA only when tp, fp and fn are all 0, which does not occur).}
#'   \item{\code{per_image}}{993 rows, one per image, strategy and parameter combination. Columns: \code{img_type}, \code{threshold}, \code{inst_type}, the five parameters, \code{file}, \code{tp}, \code{fp}, \code{fn}, \code{precision_img} (\eqn{TP/(TP+FP)}, NA if there are no predictions), \code{recall_img} and \code{f1_img} (\eqn{2TP/(2TP+FP+FN)}; 0 for an image with no predictions). This is the table used by the figure scripts.}
#'   \item{\code{inst_stats}}{6 rows, one per \code{img_type}, \code{inst_type} and parameter combination, summarizing \code{per_image}: \code{n_images}, summed \code{tp}, \code{fp}, \code{fn}, the pooled \code{precision_total}, \code{recall_total} and \code{f1_total}, and the means of the per-image values \code{precision_per_img}, \code{recall_per_img} and \code{f1_per_img} (NA images ignored).}
#'   \item{\code{best_runs}}{6 rows, one per \code{img_type} and \code{inst_type}, with columns \code{img_type}, \code{inst_type}, \code{threshold} and the five parameters. With a single combination run, \code{best_runs} is that combination for every row: \code{rgb_to_grey = "pick_red"}, \code{aug_type = "original"}, \code{thr_relative = 0.5}, \code{minsize_frac_area = 0.25}, \code{min_distance_frac_radius = 0.5}.}
#'   \item{\code{per_img_best}}{\code{per_image} restricted to the \code{best_runs} parameters (993 rows): \code{img_type}, \code{inst_type}, \code{file}, \code{f1_img}.}
#'   \item{\code{per_wide}}{\code{per_img_best} in wide form (331 rows, one per image) with \code{f1_img} in columns \code{cc}, \code{fps} and \code{recop}; images missing any strategy are dropped.}
#'   \item{\code{paired_tests}}{One row per \code{img_type}: \code{n} (paired images) and two-sided paired Wilcoxon signed-rank p-values (normal approximation, unadjusted) \code{p_cc_vs_recop}, \code{p_cc_vs_fps} and \code{p_recop_vs_fps}.}
#'   \item{\code{paired_tests_long}}{The same p-values in long form (\code{img_type}, \code{n}, \code{comparison}, \code{p}) plus \code{p_adj}, Benjamini-Hochberg adjusted within each \code{img_type} (3 comparisons).}
#'   \item{\code{p_annot}}{\code{paired_tests_long} plus plotting columns for significance brackets: \code{group1}, \code{group2}, \code{label} (\code{"ns"}, or \code{"*"}, \code{"**"}, \code{"***"} for \code{p_adj} at most 0.05, 0.01, 0.001), \code{ymax} (highest mean + SE within the \code{img_type}) and \code{y.position} (bracket height).}
#'   \item{\code{sum_df}}{One row per \code{img_type} and \code{inst_type}: \code{n} images, \code{mean_f1_img}, \code{se_f1} (standard error), and \code{mean_cell_size} (mean cell area in px², rounded, from \code{own_dbs_cell_simplemetrics_df}).}
#' }
#' @details Images are resized before inference so that cells have a goal diameter of 15 px. Each image has one row per strategy. In \code{sum_df}, mean per-image F1 is 0.93 (cc), 0.95 (fps) and 0.88 (recop) for Opera Phenix and 0.71, 0.91 and 0.85 for Keyence.
#'
#' \code{inst_type} codes follow \code{inst_label_map} in the analysis project: \code{recop} = Cellpose, \code{cc} = CC, \code{fps} = Watershed. The meaning of the five parameters is not documented here (\code{thr_relative}, \code{minsize_frac_area} and \code{min_distance_frac_radius} appear to be instance-construction settings; \code{rgb_to_grey} is the channel used, \code{pick_red} or \code{pick_green}).
#'
#' \code{inst_met$f1} was corrected after the first build of this object; earlier builds computed it from \code{ap} instead of \eqn{2TP/(2TP+FP+FN)}. \code{per_image} and everything downstream were not affected.
#' @source Metric CSVs from the instance segmentation comparison scripts in \code{zf_cht_cell_counter_project/python/experiments/analysis/} (\code{instance_seg_comparision.py}); tests and summaries built in \code{inst/data-raw/inst_seg_loader.R}.
"inst_comparision_obj_goal_fifteen"

#' @title Instance segmentation strategies compared at the original image scale, parameter sweep
#' @description Per-image F1 of three instance-construction strategies (Cellpose, connected components, watershed) across a sweep of post-processing parameters on Keyence, Opera Phenix and out-of-domain (\code{uw}) images at original scale, with the selected best parameters, paired tests and summaries. Updated loading of the \code{uw} images (051926 CSVs).
#' @format A named list of 11 elements. All tables are tibbles. Covers 104 Keyence, 227 Opera Phenix and 20 \code{uw} images (351 in total) under 24 parameter combinations per dataset.
#' \describe{
#'   \item{\code{inputs}}{List of the arguments used to build the object: \code{filepaths} (the per-dataset metric CSVs, \code{keyence_comp_inst_seg_AI_Manuscript_Images_051926.csv}, \code{chem_screen_comp_inst_seg_AI_Manuscript_Images_051926.csv} and \code{uw_comp_inst_seg_AI_Manuscript_Images_051926.csv}), \code{img_types}, \code{instance_types} (\code{"cc"}, \code{"recop"}, \code{"fps"}), \code{file_col} (\code{"file"}) and \code{threshold_keep} (0.5).}
#'   \item{\code{inst_met}}{25,272 rows, one per image, instance strategy and parameter combination at IoU threshold 0.5, reshaped from the CSVs. Columns: \code{file} (image root name), \code{threshold}, \code{ap} (\eqn{TP/(TP+FP+FN)}, not precision), \code{tp}, \code{fp}, \code{fn}, \code{improvement_ap_watershed_minus} and \code{improvement_ap_fps_minus} (filled only for \code{cc} rows, NA otherwise; carried over from the CSVs and not used downstream), the five parameters \code{rgb_to_grey}, \code{aug_type}, \code{thr_relative}, \code{minsize_frac_area} and \code{min_distance_frac_radius}, \code{img_type}, \code{inst_type}, \code{recall} (\eqn{TP/(TP+FN)}) and \code{f1} (\eqn{2TP/(2TP+FP+FN)}; NA only when tp, fp and fn are all 0, which does not occur).}
#'   \item{\code{per_image}}{25,272 rows, one per image, strategy and parameter combination. Columns: \code{img_type}, \code{threshold}, \code{inst_type}, the five parameters, \code{file}, \code{tp}, \code{fp}, \code{fn}, \code{precision_img} (\eqn{TP/(TP+FP)}, NA if there are no predictions; 24 NA rows, all Opera Phenix \code{recop} for one parameter combination that produced no predictions, tp = fp = 0 and fn = 22), \code{recall_img} and \code{f1_img} (\eqn{2TP/(2TP+FP+FN)}; 0 for an image with no predictions). This is the table used by the figure scripts.}
#'   \item{\code{inst_stats}}{216 rows, one per \code{img_type}, \code{inst_type} and parameter combination, summarizing \code{per_image}: \code{n_images}, summed \code{tp}, \code{fp}, \code{fn}, the pooled \code{precision_total}, \code{recall_total} and \code{f1_total}, and the means of the per-image values \code{precision_per_img}, \code{recall_per_img} and \code{f1_per_img} (NA images ignored).}
#'   \item{\code{best_runs}}{9 rows, one per \code{img_type} and \code{inst_type}, with columns \code{img_type}, \code{inst_type}, \code{threshold} and the five parameters. Selection: for Keyence and Opera Phenix a single shared setting of \code{thr_relative}, \code{minsize_frac_area}, \code{min_distance_frac_radius} and \code{aug_type} is chosen, restricted to the highest \code{thr_relative} in the grid (0.5) and maximizing the geometric mean over the two datasets of the best \code{fps} mean per-image F1; \code{uw} keeps its own best \code{fps} setting. \code{rgb_to_grey} takes a single value within each dataset in this sweep (\code{pick_red} for Keyence and Opera Phenix, \code{pick_green} for \code{uw}). Result: Keyence and Opera Phenix use \code{pick_red}, \code{original}, 0.5, 0.25, 0.5; \code{uw} uses \code{pick_green}, \code{original}, 0.4, 0.5, 0.5. Parameters are selected and evaluated on the same images.}
#'   \item{\code{per_img_best}}{\code{per_image} restricted to the \code{best_runs} parameters (1,053 rows): \code{img_type}, \code{inst_type}, \code{file}, \code{f1_img}.}
#'   \item{\code{per_wide}}{\code{per_img_best} in wide form (351 rows, one per image) with \code{f1_img} in columns \code{cc}, \code{fps} and \code{recop}; images missing any strategy are dropped.}
#'   \item{\code{paired_tests}}{One row per \code{img_type}: \code{n} (paired images) and two-sided paired Wilcoxon signed-rank p-values (normal approximation, unadjusted) \code{p_cc_vs_recop}, \code{p_cc_vs_fps} and \code{p_recop_vs_fps}.}
#'   \item{\code{paired_tests_long}}{The same p-values in long form (\code{img_type}, \code{n}, \code{comparison}, \code{p}) plus \code{p_adj}, Benjamini-Hochberg adjusted within each \code{img_type} (3 comparisons).}
#'   \item{\code{p_annot}}{\code{paired_tests_long} plus plotting columns for significance brackets: \code{group1}, \code{group2}, \code{label} (\code{"ns"}, or \code{"*"}, \code{"**"}, \code{"***"} for \code{p_adj} at most 0.05, 0.01, 0.001), \code{ymax} (highest mean + SE within the \code{img_type}) and \code{y.position} (bracket height).}
#'   \item{\code{sum_df}}{One row per \code{img_type} and \code{inst_type}: \code{n} images, \code{mean_f1_img}, \code{se_f1} (standard error), and \code{mean_cell_size} (mean cell area in pixels, rounded, from \code{own_dbs_cell_simplemetrics_df}).}
#' }
#' @details Each dataset has 24 parameter combinations: \code{aug_type} (\code{original}, \code{normalize_original}) x \code{thr_relative} (3 values: 0.1, 0.3, 0.5 for Keyence and Opera Phenix; 0.1, 0.2, 0.4 for \code{uw}) x \code{minsize_frac_area} (0.25, 0.5) x \code{min_distance_frac_radius} (0.25, 0.5), with \code{rgb_to_grey} fixed per dataset (\code{pick_red} for Keyence and Opera Phenix, \code{pick_green} for \code{uw}). In \code{sum_df} the mean per-image F1 of cc, fps and recop is 0.93, 0.94 and 0.47 for Opera Phenix, 0.71, 0.93 and 0.32 for Keyence, and 0.85, 0.94 and 0.98 for \code{uw}. The rounded mean cell area (\code{mean_cell_size}) is 10 px for Opera Phenix, 9 for Keyence and 173 for \code{uw}, so the Keyence and Opera Phenix cells are much smaller than the \code{uw} cells; the low \code{recop} scores on those two datasets are in line with the improvement after resizing (see \code{inst_comparision_obj_goal_fifteen}), but the cause was not tested here.
#'
#' \code{inst_type}: \code{recop} is Cellpose flow reconstruction,
#' \code{cc} is connected components, and \code{fps} is watershed with
#' farthest-point-sampling refinement. The five recorded settings are:
#' \describe{
#'   \item{\code{rgb_to_grey}}{Channel selection: \code{pick_red} or \code{pick_green}; no physical units.}
#'   \item{\code{aug_type}}{Intensity preprocessing recipe, \code{original} or \code{normalize_original}; not an instance-size parameter.}
#'   \item{\code{thr_relative}}{Unitless component-local peak-threshold factor. For each connected component in the Gaussian-smoothed image, let b be its \code{100 * thr_relative} intensity percentile and m its maximum; peaks are selected with \code{threshold_abs = b + thr_relative * (m - b)} and \code{threshold_rel = NULL}. If no peak is found, the brightest component pixel is used. This is distinct from the semantic probability and evaluation IoU thresholds.}
#'   \item{\code{minsize_frac_area}}{Unitless multiplier of median cell area. Semantic components smaller than \code{max(4, round(minsize_frac_area * med_cell_area))} pixels are removed before instance splitting.}
#'   \item{\code{min_distance_frac_radius}}{Unitless multiplier of \code{sqrt(med_cell_area / pi)}. Peak spacing is at least \code{max(1, round(multiplier * radius))} pixels, further bounded below by half the component's equivalent radius (rounded).}
#' }
#'
#' All runs used in the final paper used legacy instance segmentation: intensity peaks seed the initial watershed, and eligible large regions are further split using randomized farthest-point sampling (FPS).
#' \code{inst_met$f1} was corrected after the first build of this object; earlier builds computed it from \code{ap} instead of \eqn{2TP/(2TP+FP+FN)}. \code{per_image} and everything downstream were not affected.
#' @source Metric CSVs from the instance segmentation comparison scripts in \code{zf_cht_cell_counter_project/python/experiments/analysis/} (\code{instance_seg_comparision_constrained.py}); tests and summaries built in \code{inst/data-raw/inst_seg_loader.R}.
"inst_comparision_obj_upd_uw_loading"

#' @title Full pipeline validation instance segmentation metrics
#' @description Per-image instance segmentation metrics for the own-method (U-Net) pipeline run end to end on the validation images, comparing predicted instances with the ground-truth segmentation.
#' @format A data frame with 66 rows and 23 variables. Each row is one validation image scored under one model: 10 Keyence images (\code{dataset = "keyence"}), 23 Opera Phenix images (\code{"chem_screen"}), and all 33 images again with the combined model (\code{"combined"}). The two "annotators" are the ground truth and the prediction, so the columns named for annotators hold counts, not human annotations.
#' \describe{
#'   \item{\code{root_name}}{Character. Image name without extension; matches \code{root_name} in \code{full_img_ns_met_df}. Names beginning \code{runx_mcherry} are Keyence images; all others are Opera Phenix images.}
#'   \item{\code{first_annotator_name}}{Character. \code{"seg_gt"} in every row: the ground-truth segmentation, which plays the role of the first annotator here.}
#'   \item{\code{second_annotator_name}}{Character. \code{"inst_pred"} in every row: the predicted instances, which play the role of the second annotator.}
#'   \item{\code{count_first_annotator}}{Numeric. Ground-truth cell count for the image; equal to \code{tp + fn} and to \code{external_count}.}
#'   \item{\code{count_second_annotator}}{Numeric. Predicted cell count for the image; equal to \code{tp + fp}.}
#'   \item{\code{threshold}}{Numeric. IoU threshold used to match predicted and ground-truth instances (0.5 in every row).}
#'   \item{\code{ap}}{Numeric. Per-image \eqn{TP/(TP+FP+FN)} at the IoU threshold. This is the instance-segmentation average-precision convention, not precision; \code{ap} in \code{full_img_ns_met_df} and \code{gen_comp_pw_full_img_met_df} is precision.}
#'   \item{\code{tp}}{Numeric. Number of true positive matched instances.}
#'   \item{\code{fp}}{Numeric. Number of false positive predicted instances.}
#'   \item{\code{fn}}{Numeric. Number of false negative (missed) instances, including any \code{missing_count_correction}.}
#'   \item{\code{precision}}{Numeric. \eqn{TP/(TP+FP)}.}
#'   \item{\code{recall}}{Numeric. \eqn{TP/(TP+FN)}.}
#'   \item{\code{f1}}{Numeric. F1 score, the harmonic mean of \code{precision} and \code{recall}.}
#'   \item{\code{iou}}{Numeric. Equal to \code{f1} in every row.}
#'   \item{\code{external_count}}{Numeric. Ground-truth count taken from an external annotation table; equal to \code{count_first_annotator} in every row.}
#'   \item{\code{external_count_root_col}}{Character. Name of the key column used to match images to the external table (\code{"root_name"}).}
#'   \item{\code{external_count_col}}{Character. Name of the external-table column holding the count (\code{"count_first_annotator"}).}
#'   \item{\code{external_count_matched_root}}{Character. The image name matched in the external table.}
#'   \item{\code{count_correction_target}}{Character. Where the missing-cell correction is applied: \code{"first_fn"} in every row, that is, to the false-negative count against the first annotator.}
#'   \item{\code{missing_count_correction}}{Numeric. Number of ground-truth cells absent from the pipeline's output that were added back to the false-negative count; 0 for every Keyence image and nonzero for 8 Opera Phenix images (44 cells in total).}
#'   \item{\code{variant}}{Character. \code{"own_method"} in every row.}
#'   \item{\code{method}}{Character. \code{"own_method"} in every row.}
#'   \item{\code{dataset}}{Character. Model or dataset the pipeline was run with: \code{"keyence"} (10 images), \code{"chem_screen"} (23 images), or \code{"combined"} (the same 33 images scored with the combined model).}
#' }
#' @details Note: This reflects the metrics when using predicted CHT masks. \code{tp + fn} equals \code{count_first_annotator} in every row, including the rows with a \code{missing_count_correction}.
#' @source  Bash script calling run_count.py
#' ~/xavier_workspace/zf_cht_cell_counter_project/python/experiments/in_lab_shell/own_methods/run_full_val.sh
"full_pipeline_validation_inst_metrics"


#' Best StarDist inference configuration on held-out validation images
#'
#' Per-image evaluation metrics for the best StarDist inference settings, run on validation images not used in the parameter sweep.
#'
#' @format A data frame with 33 rows and 35 variables: one row per image, for the 23 Opera Phenix (\code{"chem_screen"}) and 10 Keyence images that were held out from the parameter sweep, scored with the best parameter combination for each dataset.
#' \describe{
#'   \item{\code{file}}{Character. Image file name (with extension).}
#'   \item{\code{threshold}}{Numeric. IoU threshold used to match predictions to ground truth (0.5 in every row).}
#'   \item{\code{cellprob_threshold}}{Logical. \code{NA} in every row; a Cellpose-only parameter.}
#'   \item{\code{epoch}}{Numeric. 0 in every row (placeholder; the models are used as pretrained, with no training epoch).}
#'   \item{\code{inst_seg_type}}{Logical. \code{NA} in every row; not used.}
#'   \item{\code{train_test}}{Character. Split label from the source CSV; \code{"test"} in every row.}
#'   \item{\code{ap}}{Numeric. \eqn{TP/(TP+FP+FN)} for the image. This is the average-precision convention used in the inference results, not precision; \code{ap} in \code{full_img_ns_met_df} is precision.}
#'   \item{\code{tp}}{Numeric. True positive count.}
#'   \item{\code{fp}}{Numeric. False positive count.}
#'   \item{\code{fn}}{Numeric. False negative count.}
#'   \item{\code{ap_in_cht}}{Numeric. \code{ap} computed from the counts inside the CHT region.}
#'   \item{\code{tp_in_cht}}{Numeric. True positives inside the CHT region.}
#'   \item{\code{fp_in_cht}}{Numeric. False positives inside the CHT region.}
#'   \item{\code{fn_in_cht}}{Numeric. False negatives inside the CHT region.}
#'   \item{\code{ap_out_cht}}{Numeric. \code{ap} computed from the counts outside the CHT region.}
#'   \item{\code{tp_out_cht}}{Numeric. True positives outside the CHT region.}
#'   \item{\code{fp_out_cht}}{Numeric. False positives outside the CHT region.}
#'   \item{\code{fn_out_cht}}{Numeric. False negatives outside the CHT region.}
#'   \item{\code{pretrained_model}}{Character. Pretrained StarDist model: \code{"2D_versatile_fluo"} in every row.}
#'   \item{\code{rgb_to_grey}}{Character. Channel handling for RGB input (\code{"pick_red"}).}
#'   \item{\code{normalize_low}}{Numeric. Lower percentile for intensity normalization (1).}
#'   \item{\code{normalize_high}}{Numeric. Upper percentile for intensity normalization (99.8).}
#'   \item{\code{rel_scale}}{Numeric. Relative image scaling applied before inference: 0.5 for Keyence and 0.25 for Opera Phenix.}
#'   \item{\code{stardist_base_scale}}{Numeric. Scale that maps the dataset's estimated object diameter to the model's average object diameter, \eqn{stardist\_avg\_diameter / estimated\_dataset\_diameter}.}
#'   \item{\code{effective_scale}}{Numeric. Final scale applied, \eqn{rel\_scale \times stardist\_base\_scale}.}
#'   \item{\code{nms_thresh}}{Numeric. Non-maximum suppression threshold: 0.4 for Keyence and 0.3 for Opera Phenix.}
#'   \item{\code{prob_thresh}}{Numeric. Object probability threshold: 0.5 for Keyence and 0.4 for Opera Phenix.}
#'   \item{\code{stardist_avg_diameter}}{Numeric. Average object diameter of the pretrained model (22).}
#'   \item{\code{estimated_dataset_diameter}}{Numeric. Estimated object diameter for the dataset (3.19 for Keyence, 3.39 for Opera Phenix).}
#'   \item{\code{crop_to_cht_bbox}}{Numeric. Whether inference was cropped to the CHT bounding box (0, no, in every row).}
#'   \item{\code{cht_bbox_halo}}{Numeric. Padding around the CHT bounding box (5; unused because no crop was applied).}
#'   \item{\code{num_workers}}{Numeric. Number of parallel workers (1).}
#'   \item{\code{worker_idx}}{Numeric. Worker index that produced the record (0).}
#'   \item{\code{stardist_gpu_memory_limit_mb}}{Logical. \code{NA} in every row; no GPU memory limit was recorded.}
#'   \item{\code{dataset}}{Character. Image set: \code{"keyence"} (10 images) or \code{"chem_screen"} (23 images, Opera Phenix).}
#' }
#' @details
#' The parameters are the best combination for each dataset, as chosen by mean per-image F1 in \code{stardist_res$best_run}; they are identical to it. The images are different from those in \code{stardist_res$best_run_df}, which are the sweep images the combination was chosen on, so F1 values differ between the two. The raw per-run inference table these records were drawn from is not included in the package.
"stardist_inf_best"

#' Best Cellpose-SAM inference configuration on held-out validation images
#'
#' Per-image evaluation metrics for the best Cellpose-SAM inference settings, run on validation images not used in the parameter sweep.
#'
#' @format A data frame with 33 rows and 26 variables: one row per image, for the 23 Opera Phenix (\code{"chem_screen"}) and 10 Keyence images that were held out from the parameter sweep, scored with the best parameter combination for each dataset.
#' \describe{
#'   \item{\code{file}}{Character. Image file name (with extension).}
#'   \item{\code{threshold}}{Numeric. IoU threshold used to match predictions to ground truth (0.5 in every row).}
#'   \item{\code{cellprob_threshold}}{Numeric. Cellpose cell-probability threshold: -1 for Keyence and -0.25 for Opera Phenix.}
#'   \item{\code{epoch}}{Numeric. 0 in every row (placeholder; the models are used as pretrained, with no training epoch).}
#'   \item{\code{inst_seg_type}}{Logical. \code{NA} in every row; not used.}
#'   \item{\code{train_test}}{Character. Split label from the source CSV; \code{"test"} in every row.}
#'   \item{\code{ap}}{Numeric. \eqn{TP/(TP+FP+FN)} for the image. This is the average-precision convention used in the inference results, not precision; \code{ap} in \code{full_img_ns_met_df} is precision.}
#'   \item{\code{tp}}{Numeric. True positive count.}
#'   \item{\code{fp}}{Numeric. False positive count.}
#'   \item{\code{fn}}{Numeric. False negative count.}
#'   \item{\code{ap_in_cht}}{Numeric. \code{ap} computed from the counts inside the CHT region.}
#'   \item{\code{tp_in_cht}}{Numeric. True positives inside the CHT region.}
#'   \item{\code{fp_in_cht}}{Numeric. False positives inside the CHT region.}
#'   \item{\code{fn_in_cht}}{Numeric. False negatives inside the CHT region.}
#'   \item{\code{ap_out_cht}}{Numeric. \code{ap} computed from the counts outside the CHT region.}
#'   \item{\code{tp_out_cht}}{Numeric. True positives outside the CHT region.}
#'   \item{\code{fp_out_cht}}{Numeric. False positives outside the CHT region.}
#'   \item{\code{fn_out_cht}}{Numeric. False negatives outside the CHT region.}
#'   \item{\code{rgb_to_grey}}{Character. Channel handling for RGB input (\code{"pick_red"}).}
#'   \item{\code{diameter}}{Numeric. Diameter value passed to Cellpose (2.13 for Keyence and 2.26 for Opera Phenix).}
#'   \item{\code{rel_scale}}{Numeric. Relative image scaling applied before inference (1.5 in both datasets).}
#'   \item{\code{flow_threshold}}{Numeric. Cellpose flow error threshold: 0.6 for Keyence and 0.8 for Opera Phenix.}
#'   \item{\code{niter}}{Numeric. Number of mask-dynamics iterations: 0 for Keyence (Cellpose default) and 1000 for Opera Phenix.}
#'   \item{\code{num_workers}}{Numeric. Number of parallel workers (1).}
#'   \item{\code{worker_idx}}{Numeric. Worker index that produced the record (0).}
#'   \item{\code{dataset}}{Character. Image set: \code{"keyence"} (10 images) or \code{"chem_screen"} (23 images, Opera Phenix).}
#' }
#' @details
#' The parameters are the best combination for each dataset, as chosen by mean per-image F1 in \code{cellpose_sam_res$best_run}; they are identical to it. The images are different from those in \code{cellpose_sam_res$best_run_df}, which are the sweep images the combination was chosen on, so F1 values differ between the two. The raw per-run inference table these records were drawn from is not included in the package.
"cellpose_inf_best"

#' Best microSAM inference configuration on held-out validation images
#'
#' Per-image evaluation metrics for the best microSAM inference settings, run on validation images not used in the parameter sweep.
#'
#' @format A data frame with 33 rows and 31 variables: one row per image, for the 23 Opera Phenix (\code{"chem_screen"}) and 10 Keyence images that were held out from the parameter sweep, scored with the best parameter combination for each dataset.
#' \describe{
#'   \item{\code{file}}{Character. Image file name (with extension).}
#'   \item{\code{threshold}}{Numeric. IoU threshold used to match predictions to ground truth (0.5 in every row).}
#'   \item{\code{cellprob_threshold}}{Logical. \code{NA} in every row; a Cellpose-only parameter.}
#'   \item{\code{epoch}}{Numeric. 0 in every row (placeholder; the models are used as pretrained, with no training epoch).}
#'   \item{\code{inst_seg_type}}{Logical. \code{NA} in every row; not used.}
#'   \item{\code{train_test}}{Character. Split label from the source CSV; \code{"test"} in every row.}
#'   \item{\code{ap}}{Numeric. \eqn{TP/(TP+FP+FN)} for the image. This is the average-precision convention used in the inference results, not precision; \code{ap} in \code{full_img_ns_met_df} is precision.}
#'   \item{\code{tp}}{Numeric. True positive count.}
#'   \item{\code{fp}}{Numeric. False positive count.}
#'   \item{\code{fn}}{Numeric. False negative count.}
#'   \item{\code{ap_in_cht}}{Numeric. \code{ap} computed from the counts inside the CHT region.}
#'   \item{\code{tp_in_cht}}{Numeric. True positives inside the CHT region.}
#'   \item{\code{fp_in_cht}}{Numeric. False positives inside the CHT region.}
#'   \item{\code{fn_in_cht}}{Numeric. False negatives inside the CHT region.}
#'   \item{\code{ap_out_cht}}{Numeric. \code{ap} computed from the counts outside the CHT region.}
#'   \item{\code{tp_out_cht}}{Numeric. True positives outside the CHT region.}
#'   \item{\code{fp_out_cht}}{Numeric. False positives outside the CHT region.}
#'   \item{\code{fn_out_cht}}{Numeric. False negatives outside the CHT region.}
#'   \item{\code{mode}}{Character. microSAM instance segmentation mode: \code{"ais"} (automatic instance segmentation) in every row.}
#'   \item{\code{rel_scale}}{Numeric. Relative image scaling applied before inference (0.5 in both datasets).}
#'   \item{\code{min_size}}{Numeric. Minimum object size kept as a cell: 74 for Keyence and 68 for Opera Phenix.}
#'   \item{\code{tile_shape}}{Character. Tile shape given to microSAM: \code{"(512, 512)"}.}
#'   \item{\code{halo}}{Character. Tile overlap: \code{"(32, 32)"} for Keyence and \code{"(64, 64)"} for Opera Phenix.}
#'   \item{\code{center_distance_threshold}}{Numeric. Threshold for center-distance predictions used to seed objects (0.3).}
#'   \item{\code{boundary_distance_threshold}}{Numeric. Threshold for boundary-distance predictions used to separate touching objects (0.3).}
#'   \item{\code{foreground_threshold}}{Numeric. Threshold for foreground probability defining object pixels: 0.3 for Keyence and 0.7 for Opera Phenix.}
#'   \item{\code{distance_smoothing}}{Numeric. Gaussian smoothing applied to distance prediction maps before watershed (0).}
#'   \item{\code{foreground_smoothing}}{Numeric. Gaussian smoothing applied to the foreground prediction map before thresholding (0.5).}
#'   \item{\code{combo_uid}}{Character. Identifier of the parameter combination, used with the workers.}
#'   \item{\code{worker_rank}}{Numeric. Worker index that produced the record (0).}
#'   \item{\code{dataset}}{Character. Image set: \code{"keyence"} (10 images) or \code{"chem_screen"} (23 images, Opera Phenix).}
#' }
#' @details
#' The parameters are the best combination for each dataset, as chosen by mean per-image F1 in \code{ms_sam_res$best_run}; they are identical to it. The images are different from those in \code{ms_sam_res$best_run_df}, which are the sweep images the combination was chosen on, so F1 values differ between the two. The raw per-run inference table these records were drawn from is not included in the package.
"microsam_inf_best"


#' @title Ibrutinib dose response curve
#' @description Human and U-Net model HSPC counts for the chemical-screen validation
#' images, used to plot the ibrutinib dose-response curve. Each row is one validation
#' image scored with one drug's treatment-specific U-Net model (the own-method
#' pipeline, not Cellpose).
#'
#' @format A data frame with 193 rows and 7 variables. There are 147 distinct images:
#' five drug-specific models (\code{model_treatment}) with 31 to 44 rows each, and the same
#' 12 untreated control images reused across the models (11 to 12 per model). Only the
#' ibrutinib rows (44) are used in the dose-response figure.
#' \describe{
#'   \item{\code{root_name}}{Character. Image name without extension.}
#'   \item{\code{model_treatment}}{Character. Drug whose treatment-specific U-Net model scored the image: \code{"crenolanib"}, \code{"dactinomycin"}, \code{"gilteritinib"}, \code{"ibrutinib"}, or \code{"quizartinib"}.}
#'   \item{\code{treatment}}{Character. Treatment applied to the imaged fish: \code{"untreated"} for control images, otherwise the drug, which always equals \code{model_treatment}.}
#'   \item{\code{treatment_clean}}{Character. \code{treatment} in lower case.}
#'   \item{\code{concentration}}{Numeric. Drug concentration in micromolar; 0 for untreated images. Nine values per model including 0; dactinomycin uses lower concentrations (0.0009 to 2) than the other four drugs (0.005 to 10).}
#'   \item{\code{mcherry_score}}{Numeric. Manual (human) count of mCherry-positive HSPCs in the image (12 to 91).}
#'   \item{\code{model_count}}{Numeric. Number of HSPCs predicted by the U-Net model for the image (0 to 140), the sum of true positives and false positives from the validation run.}
#' }
#' @details Validation data. Built by
#' \code{inst/data-raw/load_chem_screen_treatment_counts.R} from the per-drug cell-count
#' CSVs of the full-pipeline validation runs (instance segmentation type \code{"fps"}, IoU
#' threshold 0.5), joined by \code{root_name} to the treatment and human-count table
#' \code{cs_drug_map.csv}.
#' @source Validation: \code{~/zf_cht_cell_counter_project/python/experiments/in_lab_shell/own_methods/treatment_run_val.sh}
#' Training \code{~/zf_cht_cell_counter_project/python/experiments/in_lab_shell/own_methods/gpu0_treat_swp.sh + gpu1_treat_swp.sh}
#' @name chem_screen_treatment_counts_df
"chem_screen_treatment_counts_df"

#' @title Validation metrics for UW training with a variable number of training images
#' @description Per-image instance segmentation metrics for the own-method pipeline
#' trained on a varying number of UW images (2 to 12) and evaluated on the same
#' UW validation images. This is the updated version, with improved pre-processing
#' and more accurate instance segmentation calculations, using the same split.
#'
#' @format A data frame with 144 rows and 26 variables. Each row is one validation
#' image scored under one training configuration: 4 images x 6 training-set sizes
#' (\code{n_train_imgs}) x 6 configurations. The \code{hspc_1em04_cht_1em04} and
#' \code{hspc_3em04_cht_3em04} runs have one configuration each (both starting models
#' \code{"none"}), and the \code{hspc_1em05_cht_1em05} and \code{hspc_3em05_cht_3em05}
#' runs have two each (HSPC starting model \code{"combined"} or \code{"keyence"},
#' CHT starting model \code{"keyence"}). The two "annotators" are the ground truth and
#' the prediction, so the columns named for annotators hold counts, not human annotations.
#' \describe{
#'   \item{\code{root_name}}{Character. Image name without extension; one of 4 UW validation images.}
#'   \item{\code{first_annotator_name}}{Character. \code{"seg_gt"} in every row: the ground-truth segmentation, which plays the role of the first annotator.}
#'   \item{\code{second_annotator_name}}{Character. \code{"inst_pred"} in every row: the predicted instances, which play the role of the second annotator.}
#'   \item{\code{count_first_annotator}}{Numeric. Ground-truth cell count for the image (5 to 32); equal to \code{tp + fn} and to \code{external_count}.}
#'   \item{\code{count_second_annotator}}{Numeric. Predicted cell count for the image; equal to \code{tp + fp}.}
#'   \item{\code{threshold}}{Numeric. IoU threshold used to match predicted and ground-truth instances (0.5 in every row).}
#'   \item{\code{ap}}{Numeric. Per-image \eqn{TP/(TP+FP+FN)} at the IoU threshold. This is the instance-segmentation average-precision convention, not precision.}
#'   \item{\code{tp}}{Numeric. Number of true positive matched instances.}
#'   \item{\code{fp}}{Numeric. Number of false positive predicted instances.}
#'   \item{\code{fn}}{Numeric. Number of false negative (missed) instances.}
#'   \item{\code{precision}}{Numeric. \eqn{TP/(TP+FP)}.}
#'   \item{\code{recall}}{Numeric. \eqn{TP/(TP+FN)}.}
#'   \item{\code{f1}}{Numeric. F1 score, the harmonic mean of \code{precision} and \code{recall}.}
#'   \item{\code{iou}}{Numeric. Equal to \code{f1} in every row.}
#'   \item{\code{external_count}}{Numeric. Ground-truth count taken from an external annotation table; equal to \code{count_first_annotator} in every row.}
#'   \item{\code{external_count_root_col}}{Character. Name of the key column used to match images to the external table (\code{"root_name"}).}
#'   \item{\code{external_count_col}}{Character. Name of the external-table column holding the count (\code{"count_first_annotator"}).}
#'   \item{\code{external_count_matched_root}}{Character. The image name matched in the external table.}
#'   \item{\code{count_correction_target}}{Character. Where a missing-cell correction would be applied: \code{"first_fn"} in every row, that is, to the false-negative count against the first annotator.}
#'   \item{\code{missing_count_correction}}{Numeric. Number of ground-truth cells added back to the false-negative count; 0 in every row.}
#'   \item{\code{run_name}}{Character. Name of the validation run, of the form \code{<hspc_model>-<cht_model>_<n_train_imgs>} (for example \code{"none-none_10"}); internal reference.}
#'   \item{\code{interagreement_csv}}{Character. Path of the per-image metrics CSV each row was read from, on network storage and with a user-specific home-directory prefix; internal reference.}
#'   \item{\code{hspc_model}}{Character. Starting model for HSPC segmentation training: \code{"none"} (trained from scratch), \code{"keyence"}, or \code{"combined"}.}
#'   \item{\code{cht_model}}{Character. Starting model for CHT segmentation training: \code{"none"} or \code{"keyence"}.}
#'   \item{\code{n_train_imgs}}{Integer. Number of UW images used for training: 2, 4, 6, 8, 10, or 12.}
#'   \item{\code{run}}{Character. Training sweep: \code{"hspc_3em04_cht_3em04"}, \code{"hspc_1em04_cht_1em04"}, \code{"hspc_1em05_cht_1em05"}, or \code{"hspc_3em05_cht_3em05"}. The names appear to give the HSPC and CHT learning rates (for example, 3em04 for 3e-4), but this is inferred from the names.}
#' }
#' @details Built by \code{inst/data-raw/load_gfp_uw_val_metrics.R}, which reads the
#' per-run validation CSVs and parses \code{hspc_model}, \code{cht_model}, and
#' \code{n_train_imgs} from the run directory name. The no-starting-model figure uses the
#' \code{hspc_3em04_cht_3em04} run (24 rows).
"updated_uw_by_n_val_metrics"


#' @title CHT validation scores by training cutoff for below/above-cutoff Opera Phenix images
#' @description Mean per-image CHT segmentation scores on Opera Phenix validation
#' images, for CHT models trained with each tail-split cutoff (the maximum image
#' dimension, in pixels, that separates "normal" from oversized images), using the
#' same hyperparameters. Scores are summarized separately for images at or below
#' the cutoff and for images above it.
#' @format A data frame with 22 rows and 6 variables:
#' \describe{
#'   \item{\code{tail_split_cutoff}}{double. Training cutoff: the maximum image dimension in pixels used to split images into normal and large sets. Six values: 1808, 1936, 2048, 2512, 2704, and 3008. The cutoff used in the manuscript is 2048.}
#'   \item{\code{metric}}{character. Per-image score being summarized: \code{"single_dice"} is the Dice coefficient of the predicted CHT, and \code{"cell_detected_frac"} is the fraction of HSPCs that fall inside the predicted CHT (shown as a percentage and labeled "HSPCs in Pred CHT" in the figure).}
#'   \item{\code{split_size}}{character. Image set the row summarizes: \code{"normal"} for images at or below the cutoff and \code{"large"} for images above it. There are no \code{"large"} rows at the 3008 cutoff because the largest Opera Phenix image is 2998 pixels.}
#'   \item{\code{mean_score}}{double. Mean of the per-image \code{metric} score across the validation images in the group (0.64 to 0.77 for \code{"single_dice"} and 0.78 to 0.99 for \code{"cell_detected_frac"}). This is the score of the tuned model plotted on the y axis of the cutoff figure.}
#'   \item{\code{se_score}}{double. Standard error of \code{mean_score}: the standard deviation of the per-image scores divided by the square root of \code{n}.}
#'   \item{\code{n}}{integer. Number of validation images with a non-missing score in the group (2 to 23).}
#' }
#' @details run with cli.sweep_train_splits.py. Summarized from the per-image
#' results by \code{inst/data-raw/load_chem_screen_cutoff_results.R}. Each row is
#' one combination of \code{tail_split_cutoff}, \code{metric}, and
#' \code{split_size}.
#'
#' The \code{"normal"} rows reuse one 23-image validation set, restricted at each
#' cutoff to the images at or below it. The \code{"large"} rows use their own
#' validation images, chosen from the images above the cutoff and nested across
#' cutoffs; they are not drawn from the 23-image set. The normal and large rows at
#' a cutoff are therefore scored on different images, and their \code{n} values do
#' not sum to a constant.
#'
#' The 2048 cutoff comes from a different training run
#' (\code{chem_screen_cht__combo_007}, 04_07_2026) than the other five cutoffs
#' (from-scratch sweep runs \code{combo_000} to \code{combo_004}, 06_11_2026).
"cs_cutoff_metrics"


#' Own-method U-Net latency benchmark results
#'
#' @description
#' Latency benchmark results for the custom U-Net pipeline used to quantify
#' hematopoietic stem and progenitor cells (HSPCs) in zebrafish images. The
#' object contains benchmark timing, throughput, memory-use, and full-image
#' equivalent metrics for each pipeline stage, dataset, and batch size tested.
#'
#' @format A data frame with 18 rows and 32 variables. There are two rows for
#' each dataset (\code{keyence}, \code{chem_screen}, \code{combined}) and
#' pipeline stage, differing in batch size.
#' \describe{
#'   \item{\code{strategy}}{Character. \code{"own_method"} in every row (the U-Net pipeline).}
#'   \item{\code{dataset_name}}{Character. Dataset benchmarked: \code{"keyence"}, \code{"chem_screen"}, or \code{"combined"}.}
#'   \item{\code{input_scope}}{Character. Pipeline component benchmarked: \code{"cht"} (CHT segmentation on source images), \code{"hspc"} (HSPC segmentation on patches cut from the CHT crops), or \code{"prep"} (CHT crop, rotate, and patch preparation).}
#'   \item{\code{output_table}}{Character. Name of the benchmark output table or CSV-derived benchmark identifier.}
#'   \item{\code{source_file}}{Character. Absolute path to the source CSV file from which the benchmark row was read.}
#'   \item{\code{stage}}{Character. Stage name matching \code{input_scope}: \code{"cht_segmentation"}, \code{"hspc_segmentation"}, or \code{"cht_crop_rotate_patch"}.}
#'   \item{\code{n_inputs}}{Numeric. Number of inputs processed: source images for \code{"cht"} and \code{"prep"}, patches for \code{"hspc"}.}
#'   \item{\code{batch_size}}{Numeric. Batch size used for inference. For \code{"cht"} this is the source-image batch size (1 or 6); for \code{"hspc"} it is the patch batch size (16, 32, 98, or 224). \code{NA} for \code{"prep"}.}
#'   \item{\code{device}}{Character. Compute device, \code{"cuda:0"} in every row.}
#'   \item{\code{gpu_name}}{Character. GPU used, \code{"NVIDIA RTX A6000"} in every row.}
#'   \item{\code{warmup_runs}}{Numeric. Number of warmup runs before timing (0 in every row).}
#'   \item{\code{repeat_runs}}{Numeric. Number of timed repeat runs (1 in every row).}
#'   \item{\code{wall_time_mean_s}}{Numeric. Mean wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_median_s}}{Numeric. Median wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_std_s}}{Numeric. Standard deviation of wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_min_s}}{Numeric. Minimum wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_max_s}}{Numeric. Maximum wall-clock runtime in seconds across timed runs.}
#'   \item{\code{process_cpu_time_mean_s}}{Numeric. Mean CPU process time in seconds during the benchmark run.}
#'   \item{\code{throughput_inputs_per_s}}{Numeric. Raw inputs (images or patches, per \code{input_scope}) processed per second.}
#'   \item{\code{ms_per_input}}{Numeric. Milliseconds per raw benchmark input.}
#'   \item{\code{peak_cpu_ram_gb}}{Numeric. Peak CPU RAM usage in gigabytes.}
#'   \item{\code{peak_gpu_allocated_gb}}{Numeric. Peak allocated GPU memory in gigabytes as reported by the deep learning framework.}
#'   \item{\code{peak_gpu_reserved_gb}}{Numeric. Peak reserved GPU memory in gigabytes as reported by the deep learning framework.}
#'   \item{\code{nvidia_smi_gpu_vram_peak_gb}}{Numeric. Peak GPU VRAM usage in gigabytes as measured with \code{nvidia-smi}.}
#'   \item{\code{gpu_query_note}}{Character. How GPU memory usage was queried (\code{"pid_specific"}).}
#'   \item{\code{notes}}{Character. Free-text notes on the benchmark conditions, including which batch size applies (for example, source-image batch size 1 for single-image latency).}
#'   \item{\code{patches_per_full_img}}{Numeric. Number of patches corresponding to one full image: 1 for \code{"cht"} and \code{"prep"}, and 13, 14, or about 11.9 for \code{"hspc"} in Keyence, Opera Phenix, and combined, respectively.}
#'   \item{\code{n_full_img_equiv}}{Numeric. Number of full-image equivalents represented by the run.}
#'   \item{\code{n_patches_equiv}}{Numeric. Number of patch equivalents represented by the run.}
#'   \item{\code{throughput_full_img_equiv_per_s}}{Numeric. Full-image equivalents processed per second, \eqn{1000 / ms\_per\_full\_img\_equiv}.}
#'   \item{\code{ms_per_full_img_equiv}}{Numeric. Milliseconds per full-image equivalent, \eqn{wall\_time\_mean\_s \times 1000 / n\_full\_img\_equiv}. For \code{"hspc"} rows this scales the per-patch time up to a whole image.}
#'   \item{\code{ms_per_input_original}}{Numeric. Copy of \code{ms_per_input} kept before the full-image-equivalent conversion; identical to \code{ms_per_input} in every row.}
#' }
#'
#' @details
#' Combined from the benchmark CSVs by
#' \code{inst/data-raw/combine_own_method_compute_sweeps.R}. The full-image
#' equivalent columns are derived there; for the \code{"combined"} dataset the
#' CHT image count is the sum of the Keyence and Opera Phenix counts.
"own_method_latency_df"

#' Generalist model latency and throughput benchmark results
#'
#' @description
#' Latency and throughput benchmark results for the generalist cell-segmentation
#' models (Cellpose-SAM, microSAM, and StarDist) on zebrafish image inputs. The
#' object contains timing, throughput, memory-use, and full-image-equivalent
#' metrics across models, datasets, input scopes, and batch sizes.
#'
#' @format A data frame with 56 rows and 34 variables. Rows are of two kinds,
#' distinguished by \code{comparison_dir}: 27 \code{"main"} single-image
#' latency rows (3 models x 3 datasets x 3 input scopes) and 29
#' \code{"throughput"} rows (Cellpose-SAM only, 3 datasets x 3 input scopes, with
#' several batch sizes each).
#' \describe{
#'   \item{\code{strategy}}{Character. Model benchmarked: \code{"cellpose-sam"}, \code{"microsam"}, or \code{"stardist"}. These spellings differ from the \code{"cellpose_sam"} and \code{"micro_sam"} used in other objects; scripts normalize them.}
#'   \item{\code{dataset_name}}{Character. Dataset benchmarked: \code{"keyence"}, \code{"chem_screen"}, or \code{"combined"}.}
#'   \item{\code{input_scope}}{Character. Input representation passed to the model: \code{"full_img"}, \code{"cht"} (CHT crop), or \code{"patches"}.}
#'   \item{\code{benchmark_table}}{Character. Name of the benchmark table or CSV-derived benchmark identifier.}
#'   \item{\code{source_file}}{Character. Absolute path to the source CSV file from which the benchmark row was read.}
#'   \item{\code{stage}}{Character. \code{"single_image_latency"} for all \code{"main"} rows and \code{"hspc_segmentation"} for all \code{"throughput"} rows.}
#'   \item{\code{n_inputs}}{Numeric. Number of raw inputs processed in the run (images, CHT crops, or patches, per \code{input_scope}).}
#'   \item{\code{batch_size}}{Numeric. Batch size or internal batch size used during inference.}
#'   \item{\code{device}}{Character. Compute device, \code{"cuda:0"} in every row.}
#'   \item{\code{gpu_name}}{Character. GPU used, \code{"NVIDIA RTX A6000"} in every row.}
#'   \item{\code{warmup_runs}}{Numeric. Number of warmup runs before timing (0 in every row).}
#'   \item{\code{repeat_runs}}{Numeric. Number of timed repeat runs (1 or 2).}
#'   \item{\code{wall_time_mean_s}}{Numeric. Mean wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_median_s}}{Numeric. Median wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_std_s}}{Numeric. Standard deviation of wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_min_s}}{Numeric. Minimum wall-clock runtime in seconds across timed runs.}
#'   \item{\code{wall_time_max_s}}{Numeric. Maximum wall-clock runtime in seconds across timed runs.}
#'   \item{\code{process_cpu_time_mean_s}}{Numeric. Mean CPU process time in seconds during the benchmark run.}
#'   \item{\code{throughput_inputs_per_s}}{Numeric. Raw inputs processed per second.}
#'   \item{\code{ms_per_input}}{Numeric. Milliseconds per raw benchmark input.}
#'   \item{\code{peak_cpu_ram_gb}}{Numeric. Peak CPU RAM usage in gigabytes.}
#'   \item{\code{peak_gpu_allocated_gb}}{Numeric. Peak allocated GPU memory in gigabytes as reported by the deep learning framework.}
#'   \item{\code{peak_gpu_reserved_gb}}{Numeric. Peak reserved GPU memory in gigabytes as reported by the deep learning framework.}
#'   \item{\code{nvidia_smi_gpu_vram_peak_gb}}{Numeric. Peak GPU VRAM usage in gigabytes as measured with \code{nvidia-smi}.}
#'   \item{\code{gpu_query_note}}{Character. How GPU memory usage was queried (for example \code{"pid_specific"}).}
#'   \item{\code{output_path}}{Character. Path to benchmark output files when available.}
#'   \item{\code{notes}}{Character. Free-text notes on the benchmark conditions, including the benchmark type, internal batch size, dataset, and input scope.}
#'   \item{\code{comparison_dir}}{Character. \code{"main"} for the final single-image latency benchmarks or \code{"throughput"} for the throughput-sweep benchmarks, inferred from the source file path.}
#'   \item{\code{patches_per_full_img}}{Numeric. Number of patches corresponding to one full image: 1 for non-patch scopes, and 13, 14, or about 11.9 for \code{"patches"} in Keyence, Opera Phenix, and combined, respectively.}
#'   \item{\code{n_full_img_equiv}}{Numeric. Number of full-image equivalents represented by the run.}
#'   \item{\code{n_patches_equiv}}{Numeric. Number of patch equivalents represented by the run.}
#'   \item{\code{throughput_full_img_equiv_per_s}}{Numeric. Full-image equivalents processed per second, \eqn{1000 / ms\_per\_full\_img\_equiv}.}
#'   \item{\code{ms_per_full_img_equiv}}{Numeric. Milliseconds per full-image equivalent, \eqn{wall\_time\_mean\_s \times 1000 / n\_full\_img\_equiv}. For \code{"patches"} rows this scales the per-patch time up to a whole image.}
#'   \item{\code{ms_per_input_original}}{Numeric. Copy of \code{ms_per_input} kept before the full-image-equivalent conversion; identical to \code{ms_per_input} in every row.}
#' }
#'
#' @details
#' Latency (\code{comparison_dir = "main"}) ran with
#' \code{/zf_cht_cell_counter_project/python/experiments/in_lab_shell/inference/benchmark_generalist_latency_from_csv.sh}.
#' Throughput (\code{comparison_dir = "throughput"}) ran with
#' \code{/zf_cht_cell_counter_project/python/experiments/in_lab_shell/inference/benchmark_generalist_oom_sweep_from_csv.sh}.
#' Throughput results exist only for Cellpose-SAM, because StarDist and microSAM
#' do not support multi-image batch inference. Built by
#' \code{inst/data-raw/combine_generalist_compute_sweeps.R}.
"gen_latency_throughput_dervied_obj"

#' @title Excluded images for ibrutinib and untreated runs
#' @description Image-level exclusion decisions for the ibrutinib dose-response plates and their untreated controls in the Opera Phenix chemical screen. The first annotator decided which images to exclude based on gross image characteristics (for example blank wells, dead embryos, or the CHT not being visible).
#' @format A tibble with 96 rows and 7 variables. Each row is one well (image) from one of two plates:
#' \describe{
#'   \item{\code{image_date}}{character Plate/imaging date, \code{"08292025"} (64 rows) or \code{"12092025"} (32 rows). Matches the date suffix of \code{root_name} in \code{chem_screen_treatment_counts_df}. The source CSV for the first plate is named \code{08282025_analysis.csv} but is stored in the \code{08292025} folder and its images are dated 08292025.}
#'   \item{\code{well}}{character Well on the plate, letter then number, for example \code{"A12"}. Unique within \code{image_date} but repeated across the two plates; \code{paste0(well, "_", image_date)} gives the \code{root_name} used in \code{chem_screen_treatment_counts_df}.}
#'   \item{\code{treatment}}{character \code{"ibrutinib"} (64 rows, 32 per plate) or \code{"untreated"} (32 rows, all from the 08292025 plate).}
#'   \item{\code{concentration}}{numeric Drug concentration; 0 for untreated. Ibrutinib has eight concentrations (0.005, 0.014, 0.041, 0.123, 0.37, 1.11, 3.33, 10), four wells per concentration per plate.}
#'   \item{\code{usable}}{logical \code{TRUE} if the image was kept for the dose-response analysis (44 rows: 32 ibrutinib and 12 untreated), \code{FALSE} if it was excluded (52 rows: 32 ibrutinib and 20 untreated).}
#'   \item{\code{mcherry_score}}{numeric The first annotator's mCherry cell count for the image. It is 0 for every excluded image (the image was not scored) and at least 13 for every retained image, so it should not be averaged across all rows.}
#'   \item{\code{note}}{character Reason for exclusion, recorded only for the 08292025 plate. Values: \code{"blank"} (24), \code{"yolk-focused"} (8), \code{"partial CHT"} (2), and one each of \code{"dead"}, \code{"fragmented image"}, \code{"auto-fluorescence"}, \code{"poor segmentation"}, \code{"orientation"} and \code{"orientation/yolk-focused"}. NA for all retained rows (44), for all 11 excluded 12092025 images (that plate has no notes), and for one excluded 08292025 image, so an NA note on an excluded image means "no reason recorded".}
#' }
#' @details The retained images (\code{usable = TRUE}) are exactly the 44 images in \code{chem_screen_treatment_counts_df} (the ibrutinib model: 32 ibrutinib and 12 untreated), and their \code{mcherry_score} values equal the scores there. Per-plate retention: 08292025 has 23 of 64 retained (11 ibrutinib, 12 untreated); 12092025 has 21 of 32 retained. Used by \code{sup_cs_exclude_sum.R} to build the QC retention and exclusion-reason tables. Built by \code{inst/data-raw/excluded_cs_images.R}, which reads the two per-plate analysis CSVs and keeps ibrutinib and untreated wells.
#' @source Per-plate analysis CSVs in the AI_Manuscript_Images share: \code{08292025_images_and_analysis/08282025_analysis.csv} and \code{12092025_images_and_analysis/12092025_analysis.csv}.
"chem_screen_excluded_imgs"

#' U-Net Training Hyperparameters
#'
#' Training set sizes, preprocessing and augmentation settings, initialization,
#' loss configuration, and optimization hyperparameters for the six U-Net
#' training configurations of the in-lab method: HSPC models for Keyence, Opera
#' Phenix (\code{chem_screen}), and the combined dataset, and CHT models for
#' Keyence and Opera Phenix plus a large-image CHT fine-tune for Opera Phenix.
#'
#' @format A data frame with 6 rows and 23 variables:
#' \describe{
#'   \item{\code{dataset}}{Character. \code{"keyence"}, \code{"chem_screen"} (Opera Phenix), or \code{"combined"}. The combined dataset has an HSPC model only.}
#'   \item{\code{model_key}}{Character. Configuration identifier: \code{"model_hspc"}, \code{"model_cht"}, or \code{"model_cht_large"}. \code{dataset} and \code{model_key} together identify a row.}
#'   \item{\code{model_family}}{Character. \code{"hspc"}, \code{"cht"}, or \code{"cht_large"}; the \code{model_key} without the \code{model_} prefix.}
#'   \item{\code{train_size}}{Integer. Number of matched input/mask file pairs before augmentation: the trainer saves \code{len(train_dataset) / train_aug_multiply}. HSPC inputs are patch files; CHT inputs are source images/crops. This is not the number of original microscopy images for HSPC training.}
#'   \item{\code{test_size}}{Integer. Size of the held-out set used during training (for early stopping and model selection), in the same unit as \code{train_size}.}
#'   \item{\code{train_dim}}{Integer. Side length in pixels of the model input: the patch size for HSPC models (64 Keyence; 128 Opera Phenix and combined) and the input image size for CHT models (640 Keyence; 1024 Opera Phenix).}
#'   \item{\code{starting_model}}{Character. Checkpoint used to initialize training. NA (random initialization) in every row except \code{model_cht_large}, where it is the file path of the best checkpoint of the Opera Phenix CHT run \code{chem_screen_cht__combo_007} (the 2048 px cutoff run in \code{cs_cutoff_metrics}). This path is a machine-specific internal reference.}
#'   \item{\code{pos_weight}}{Numeric. Weight on positive-class pixels in the weighted binary cross-entropy loss. Set only for the CHT rows (5.12 Keyence, 10.89 Opera Phenix, 13.27 Opera Phenix large); NA for HSPC rows, which use a loss weight map instead (see \code{loss_weightmap_use}).}
#'   \item{\code{aug_type}}{Character. Augmentation and preprocessing: \code{"original"} (no rotation or normalization), \code{"original_rotation"} (random rotation, shown as -30 to +30 degrees in the supplementary table), or \code{"normalize_original"} (percentile normalization).}
#'   \item{\code{rgb_to_grey}}{Character. Channel handling when converting to grayscale; \code{"pick_red"} (the red channel) in every row.}
#'   \item{\code{train_aug_multiply}}{Integer. Augmented copies generated per training example; 3 in every row.}
#'   \item{\code{batch_size}}{Integer. Training batch size.}
#'   \item{\code{learning_rate}}{Numeric. Learning rate of the optimizer.}
#'   \item{\code{epochs}}{Integer. Maximum number of training epochs (120 to 500); training can stop earlier (see \code{number_non_improve}).}
#'   \item{\code{fract_cell_threshold}}{Numeric. Legacy cell/CHT overlap-fraction argument (unitless; 0.7 in every row). The inspected trainer accepts and records it but does not use it for sample selection. Its docstring marks the overlap rule deprecated in favor of cell-center inclusion in the CHT.}
#'   \item{\code{needs_interpol}}{Logical. Legacy interpolation flag, TRUE for HSPC and FALSE for CHT rows. It is recorded but unused by the inspected training loop; it does not establish whether inputs or masks were resized. Resizing is controlled by dataset transforms.}
#'   \item{\code{mask_type}}{Character. Training target: \code{"hspc"} for HSPC models or \code{"tail"} for CHT (tail) masks.}
#'   \item{\code{weighted_BCEWithLogitsLoss}}{Logical. TRUE for the CHT rows (class-weighted BCE with \code{pos_weight}) and FALSE for the HSPC rows.}
#'   \item{\code{loss_function}}{Character. \code{"weighted_bce"} in every row.}
#'   \item{\code{loss_cht_only}}{Logical. Whether loss was restricted to the CHT region; FALSE in every row.}
#'   \item{\code{loss_weightmap_use}}{Logical. Whether a spatial weight map was used in the loss; TRUE for the HSPC rows and FALSE for the CHT rows.}
#'   \item{\code{optimizer}}{Character. \code{"AdamW"} in every row.}
#'   \item{\code{number_non_improve}}{Integer. Early-stopping patience: epochs without validation improvement allowed before stopping (10, 20, or 5).}
#' }
#'
#' @details
#' Each row is one trained U-Net configuration. \code{model_family} determines
#' the loss setup: CHT rows use class-weighted BCE (\code{pos_weight}) and no
#' weight map, whereas HSPC rows use a weight map and have no \code{pos_weight}.
#' Constant columns (\code{rgb_to_grey}, \code{train_aug_multiply},
#' \code{fract_cell_threshold}, \code{loss_function}, \code{loss_cht_only},
#' \code{optimizer}) are retained to document the full training setup. Used by
#' \code{sup_unet_training_settings.R} to build the supplementary table of
#' U-Net training settings. Built by
#' \code{inst/data-raw/load_unet_training_metadata.R}, which reads the defaults
#' from the Python \code{zf_cht_cell_counter} model setup via \pkg{reticulate}.
#'
#' @name unet_training_hyperparams_df
#' @docType data
#' @keywords datasets
#'
"unet_training_hyperparams_df"

#' Dataset characterization table inputs
#'
#' Precomputed dataset characterization summaries used to generate the
#' supplementary \pkg{gt} table describing the annotated zebrafish CHT imaging
#' datasets (Keyence, Chem Screen / Opera Phenix, and the UW CD41-GFP
#' flk-mCherry two-channel images).
#'
#' The object stores already-formatted table data, a default output path, and
#' column labels so that the \pkg{gt} table can be recreated without rereading
#' or reshaping the original split-summary CSV files.
#'
#' @format A named list with 2 top-level elements:
#' \describe{
#'   \item{\code{combined}}{A named list with three elements:
#'   \describe{
#'     \item{\code{table_data}}{A data frame with 12 rows (3 datasets x 4
#'     splits) and 17 variables. All columns are character: numbers are
#'     already formatted for display (counts as integers, other values to two
#'     decimals, "mean +/- SD" strings), and empty strings mark values that do not
#'     apply.
#'     \describe{
#'       \item{\code{dataset_name}}{Dataset name: \code{"Keyence"},
#'       \code{"Chem Screen"} (the Opera Phenix images; the figure script
#'       relabels it "Opera Phenix"), or \code{"CD41-GFP flk-mCherry"} (the UW
#'       two-channel images).}
#'       \item{\code{microscope}}{Microscope: \code{"Keyence BZ-X710"},
#'       \code{"Opera Phenix\nHigh-Content"} (contains a literal newline), or
#'       \code{"Nikon A1plus"}.}
#'       \item{\code{magnification}}{Objective magnification: \code{"20x"}
#'       (Keyence), \code{"20x"} (Chem Screen), \code{"25x"} (UW).}
#'       \item{\code{dataset_label}}{HTML-formatted dataset label (name,
#'       microscope, magnification) used as the \pkg{gt} row-group label. The
#'       figure script rebuilds it after renaming "Chem Screen".}
#'       \item{\code{split_dir}}{Internal split name: \code{"all"},
#'       \code{"train"}, \code{"test"}, or \code{"validation"}.}
#'       \item{\code{split}}{Manuscript-facing split label. Note the naming:
#'       \code{"test"} is labeled "Tuning / in-training validation" and
#'       \code{"validation"} is labeled "Independent test".}
#'       \item{\code{images}}{Number of images in the split.}
#'       \item{\code{image_percent_of_dataset}}{Percentage of the dataset's
#'       images in the split.}
#'       \item{\code{hspc_instances}}{Total number of annotated HSPC instances
#'       in the split.}
#'       \item{\code{hspc_instances_mean_sd}}{Mean and standard deviation of
#'       annotated HSPC instances per image.}
#'       \item{\code{cell_size_mean_sd}}{Mean and standard deviation of annotated instance area in square pixels (px²), pooled over cells in
#'       the split. `dataset_characterization.py` counts mask pixels for each
#'       positive instance ID; a binary 0/1 mask is first split into connected
#'       components with connectivity 1. The summary uses the cell-wise mean
#'       and sample SD (`pandas.Series.std`, `ddof = 1`), not cell diameter.
#'       The legacy field name and rendered label "Cell size (px)" are retained;
#'       their verified measurement is area in px².}
#'       \item{\code{height_mean_sd}}{Mean and standard deviation of image
#'       height in pixels (SD is 0 for Keyence at 480 px and UW at 512 px,
#'       which have fixed image sizes).}
#'       \item{\code{width_mean_sd}}{Mean and standard deviation of image width
#'       in pixels (640 px for Keyence and 1024 px for UW, SD 0).}
#'       \item{\code{cht_area_fraction_mean_sd}}{Mean and standard deviation of
#'       the fraction of image area occupied by the CHT annotation.}
#'       \item{\code{imaging_date_counts}}{Number of images per imaging date,
#'       as \code{"date=n; date=n"}. Date formats differ between datasets:
#'       \code{MMDDYYYY} for Keyence and Chem Screen, \code{MM.DD.YY} for UW.}
#'       \item{\code{genotype_counts}}{Number of images per genotype. Empty
#'       for Keyence and Chem Screen; \code{"WT"} and \code{"adrb3a-hetxhom"}
#'       for UW.}
#'       \item{\code{imaging_time_counts}}{Number of images per imaging time:
#'       \code{"72hpf"} and \code{"96hpf"} for Keyence, \code{"72hpf"} for Chem
#'       Screen, \code{"3dpf"} for UW.}
#'     }}
#'     \item{\code{output_path}}{Character. Output path used for the rendered
#'     table when it was generated (machine-specific, internal reference).}
#'     \item{\code{show_metadata_columns}}{Logical, \code{FALSE}. The
#'     microscope and magnification columns are hidden in the table; that
#'     information appears in the row-group label instead.}
#'   }}
#'   \item{\code{metric_labels}}{A named list of 11 character labels mapping
#'   the metric columns of \code{table_data} (\code{images} through
#'   \code{imaging_time_counts}) to \pkg{gt} column labels.}
#' }
#'
#' @details
#' Built by \code{inst/data-raw/load_dataset_characterization.R} from the
#' \code{*_split_summary.csv} files written by the Python function
#' \code{characterize_dataset_directory()}. Each dataset has four rows: all
#' images, training, tuning (\code{"test"}), and independent test
#' (\code{"validation"}). Images and HSPC counts of the three splits sum to the
#' "All images" row in every dataset (Keyence 84/10/10 of 104, Chem Screen
#' 181/23/23 of 227, UW 12/4/4 of 20). The object holds the formatted inputs
#' only, not the rendered \pkg{gt} table.
#'
#' @source
#' Internal split summaries of the Keyence, Chem Screen (Opera Phenix), and UW
#' two-channel image annotations.
#'
#' @keywords datasets
"dataset_characterization_df"


#' Hard-coded diameter-aware rescaling settings per generalist model/dataset
#'
#' Tabulated relative rescaling factor / estimated object diameter used for
#' each generalist segmentation model (StarDist, microSAM, Cellpose-SAM),
#' dataset (Keyence, Opera Phenix, Combined), and input representation
#' (Full Img, CHT, CHT+Patch). Manually curated to summarize the parameter
#' choices used for Supplementary Table S4.
#'
#' @format A data frame with 3 rows and 10 variables:
#' \describe{
#'   \item{\code{Input}}{Input representation: "Full Img", "CHT", or "CHT+Patch".}
#'   \item{\code{Keyence_StarDist}, \code{Keyence_mcSAM}, \code{Keyence_CpSAM}}{Rescaling factor / estimated diameter (px) for Keyence.}
#'   \item{\code{Chem_StarDist}, \code{Chem_mcSAM}, \code{Chem_CpSAM}}{Rescaling factor / estimated diameter (px) for Opera Phenix (chem screen).}
#'   \item{\code{Combined_StarDist}, \code{Combined_mcSAM}, \code{Combined_CpSAM}}{Rescaling factor / estimated diameter (px) for the combined dataset.}
#' }
#' @details
#' Built by \code{inst/data-raw/create_gen_tab.R}. Consumed by the
#' \code{zf_im} analysis repo's \code{R/figs/staging/sup_generalist_rescale_table.R}
#' to build Supplementary Table S4.
#' @keywords datasets
"gen_tab"

#' Best own-method (U-Net) validation runs per dataset
#'
#' Per-image validation metrics of the single best own-method (in-lab U-Net)
#' training run for each dataset, taken from \code{own_hspc_validation_all} at
#' a fixed probability threshold of 0.5 and the \code{fps} post-processing.
#'
#' @format A data frame (class \code{data.frame}) with 66 rows and 59 variables:
#'   one row per held-out image (10 Keyence, 23 chem_screen, 33 combined) for
#'   the selected run of each dataset. The first 54 columns are inherited
#'   unchanged from \code{own_hspc_validation_all} (see its documentation for
#'   training settings, run metadata and path columns); five are added:
#' \describe{
#'   \item{\code{method}}{Always \code{"own_method"}.}
#'   \item{\code{count}}{\code{tp + fn}, the ground-truth cell count of the image.}
#'   \item{\code{recall}}{\code{tp / (tp + fn)}, 0 when the denominator is 0.}
#'   \item{\code{precision}}{\code{tp / (tp + fp)}, 0 when the denominator is 0.}
#'   \item{\code{f1}}{Harmonic mean of \code{precision} and \code{recall}
#'     (\code{2tp / (2tp + fp + fn)}), 0 when both are 0.}
#' }
#' The inherited \code{ap} column is recomputed as \code{tp / (tp + fp + fn)}
#' (not average precision). \code{threshold} is a probability threshold of 0.5 in every row; \code{inst_seg_type} is \code{fps}
#' in every row.
#'
#' @details
#' Built by \code{inst/data-raw/best_current_own_runs.R}, which replicates the
#' \code{best_json_path_per_dataset} logic of the analysis repo's
#' \code{R/globals.R} (the same logic is repeated in
#' \code{inst/data-raw/gpu_cost_summaries.R}; keep the copies in sync).
#' For each dataset, the run (\code{best_json_path}) with the highest mean
#' per-image F1 among the \code{fps} rows at \code{threshold} 0.5 is kept, and
#' only that run's rows at those settings are retained.
#'
#' \code{own_met_summary}.
#' @keywords datasets
"best_current_own_runs"

#' Combined per-image F1 table across methods, datasets, and variants
#'
#' One row per (file, method, dataset, plot_variant) with per-image F1,
#' combining interhuman agreement, the own-method (U-Net) pipeline, and all
#' generalist model/variant combinations into a single tidy table for
#' plotting.
#'
#' @format A data frame with 890 rows and 5 variables:
#' \describe{
#'   \item{\code{file}}{Image file name.}
#'   \item{\code{method}}{Factor: \code{"interhuman"}, \code{"own_method"}, or a generalist method name.}
#'   \item{\code{dataset}}{Factor: \code{"keyence"}, \code{"chem_screen"}, or \code{"combined"}.}
#'   \item{\code{plot_variant}}{Factor: \code{"interhuman"}, \code{"own_method"}, or an input-rescaling variant (\code{"no_scale"}, \code{"full_img"}, \code{"cht"}, \code{"patchwise"}).}
#'   \item{\code{f1}}{Per-image F1 score at IoU 0.5.}
#' }
#' @details
#' Derived from \code{full_img_ns_met_df}, \code{gen_comp_pw_full_img_met_df},
#' and \code{best_current_own_runs} by
#' \code{inst/data-raw/plot_metrics_tbl.R}, replicating logic previously
#' computed in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there by \code{f1_across_variants_upd.R} and
#' \code{latency_sgl_img_f1_scatter.R}.
#' @keywords datasets
"plot_metrics_tbl"

#' Fastest single-image latency run per generalist strategy/dataset/input scope ("main" comparison)
#'
#' \code{gen_latency_throughput_dervied_obj}, filtered to
#' \code{comparison_dir == "main"} and reduced to the minimum
#' \code{ms_per_full_img_equiv} row per (strategy, dataset, input scope).
#'
#' @format A grouped data frame with 27 rows and 34 variables, grouped by
#'   (\code{strategy}, \code{dataset_name}, \code{input_scope}): one row for each
#'   of 3 models (\code{"cellpose-sam"}, \code{"microsam"}, \code{"stardist"}), 3
#'   datasets, and 3 input scopes (\code{"full_img"}, \code{"cht"},
#'   \code{"patches"}). Columns are inherited unchanged from
#'   \code{gen_latency_throughput_dervied_obj} (benchmark run metadata,
#'   wall-clock/CPU/GPU timing, and derived throughput/latency-per-full-image-
#'   equivalent columns), including the hyphenated \code{strategy} spellings. The
#'   retained run is the batch size with the lowest latency.
#' @details
#' Derived by \code{inst/data-raw/latency_throughput_best_runs.R}, replicating
#' logic previously computed in the \code{zf_im} analysis repo's
#' \code{R/global_objects.R}. Consumed there by
#' \code{sup_latency_throughput_tbl.R} and \code{latency_sgl_img_f1_scatter.R}.
#' @keywords datasets
"best_gen_sgl_img_latency_df"

#' Fastest own-method (U-Net) run per dataset and pipeline stage
#'
#' \code{own_method_latency_df}, reduced to the minimum
#' \code{ms_per_full_img_equiv} row per (strategy, dataset, input scope).
#' Despite the name, this is not from a separate throughput sweep: it is the
#' fastest batch-size setting in the own-method latency benchmark for each stage.
#'
#' @format A data frame with 9 rows and 32 variables: one row for each of 3
#'   datasets and 3 input scopes (\code{"cht"}, \code{"hspc"}, \code{"prep"}).
#'   Columns are inherited unchanged from \code{own_method_latency_df}
#'   (benchmark run metadata, wall-clock/CPU/GPU timing, and derived
#'   throughput/latency-per-full-image-equivalent columns). The retained batch sizes are 1
#'   (\code{"cht"}) and 32, 98, or 224 (\code{"hspc"}); \code{batch_size} is
#'   \code{NA} for \code{"prep"}.
#' @details
#' Derived by \code{inst/data-raw/latency_throughput_best_runs.R}, replicating
#' logic previously computed in the \code{zf_im} analysis repo's
#' \code{R/global_objects.R}. Consumed there by the throughput table in
#' \code{sup_latency_throughput_tbl.R}; the latency table in that script uses
#' \code{own_method_latency_df} directly, restricted to CHT batch size 1, HSPC
#' batch size 16, and the preparation stage.
#' @keywords datasets
"best_own_method_throughput"

#' Fastest throughput-sweep run per Cellpose-SAM dataset/input scope
#'
#' \code{gen_latency_throughput_dervied_obj}, filtered to
#' \code{comparison_dir == "throughput"} and reduced to the minimum
#' \code{ms_per_full_img_equiv} row per (strategy, dataset, input scope).
#'
#' @format A data frame with 9 rows and 34 variables: Cellpose-SAM only, one row
#'   for each of 3 datasets and 3 input scopes (\code{"full_img"}, \code{"cht"},
#'   \code{"patches"}). Columns are inherited unchanged from
#'   \code{gen_latency_throughput_dervied_obj} (benchmark run metadata,
#'   wall-clock/CPU/GPU timing, and derived throughput/latency-per-full-image-
#'   equivalent columns). \code{stage} is \code{"hspc_segmentation"} in every
#'   row, and the retained batch sizes are 16, 32, or 64.
#' @details
#' There are no StarDist or microSAM rows because those models do not support
#' multi-image batch inference, so no throughput sweep was run for them. Derived
#' by \code{inst/data-raw/latency_throughput_best_runs.R}, replicating logic
#' previously computed in the \code{zf_im} analysis repo's
#' \code{R/global_objects.R}. Consumed there by
#' \code{sup_latency_throughput_tbl.R}.
#' @keywords datasets
"best_gen_throughput_df"

#' Mean F1 x GPU training cost summary for generalist models
#'
#' Mean per-image F1 joined to total training GPU-GB-hours, for every
#' (method, variant, dataset) combination among the generalist segmentation
#' models.
#'
#' @format A data frame with 27 rows and 9 variables:
#' \describe{
#'   \item{\code{method}}{Generalist method name (e.g. \code{"cellpose_sam"}, \code{"stardist"}, \code{"micro_sam"}).}
#'   \item{\code{variant}}{Input handling used in training and evaluation: \code{"full_img"} (rescaled full image), \code{"cht"} (CHT crop), or \code{"patchwise"} (CHT patches). There is no \code{"no_scale"} variant in this object.}
#'   \item{\code{dataset}}{Dataset identifier.}
#'   \item{\code{mean_f1}}{Mean per-image F1 across \code{gen_comp_pw_full_img_met_df} rows for this group.}
#'   \item{\code{total_epoch_seconds}}{Total training wall-clock seconds summed across epochs.}
#'   \item{\code{gpu_gb_seconds}}{Sum of (peak GPU VRAM GB x epoch seconds).}
#'   \item{\code{gpu_gb_hours}}{\code{gpu_gb_seconds / 3600}.}
#'   \item{\code{mean_gpu_vram_gb_weighted}}{\code{gpu_gb_seconds / total_epoch_seconds}.}
#'   \item{\code{mean_train_param}}{Mean trainable parameter count.}
#' }
#' @details
#' Derived from \code{gen_comp_pw_full_img_rt_df} and
#' \code{gen_comp_pw_full_img_met_df} by
#' \code{inst/data-raw/gpu_cost_summaries.R}, replicating logic previously
#' computed in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there by \code{gpu_combined_cost_barplot.R}'s
#' \code{hspc_cost_summary}.
#' @keywords datasets
"met_summary_gen_swp"

#' Mean F1 x GPU training cost summary for the own-method (U-Net) pipeline
#'
#' Mean per-image F1 (from \code{best_current_own_runs}) joined to total
#' training GPU-GB-hours (from \code{own_hspc_runtime_all}, restricted to each
#' dataset's best training run), per dataset.
#'
#' @format A data frame with 3 rows and 9 variables; same columns as
#'   \code{met_summary_gen_swp}, with \code{method} and \code{variant} always
#'   \code{"own_method"}.
#' @details
#' Derived from \code{own_hspc_runtime_all} and \code{best_current_own_runs}
#' by \code{inst/data-raw/gpu_cost_summaries.R}, replicating logic previously
#' computed in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there by \code{gpu_combined_cost_barplot.R}'s
#' \code{hspc_cost_summary}.
#' @keywords datasets
"own_met_summary"

#' Best-parameter-combination summary for Cellpose-SAM inference sweeps
#'
#' Per-parameter-combination mean metrics from the Cellpose-SAM inference sweep, the best combination for each dataset, and the per-image results behind that best combination.
#'
#' @format A list with 3 elements:
#' \describe{
#'   \item{\code{summary_df}}{A data frame with 576 rows and 28 variables: one row per parameter combination and dataset (288 per dataset: relative scale 0.25 to 1.5, flow threshold 0.2 to 0.8, cell-probability threshold -1 to 0, and 0, 1000, or 2000 iterations). The columns are the sweep parameters (\code{diameter}, \code{rel_scale}, \code{flow_threshold}, \code{cellprob_threshold}, \code{niter}), \code{dataset}, and the metrics below, each a mean over the \code{n_files} sweep images of the per-image value (for example, \code{mean_f1} is the mean per-image F1).
#'     \describe{
#'       \item{\code{mean_tp}, \code{mean_fp}, \code{mean_fn}}{Mean per-image true positive, false positive, and false negative counts.}
#'       \item{\code{mean_tp_in_cht}, \code{mean_fp_in_cht}, \code{mean_fn_in_cht}}{The same counts inside the CHT region.}
#'       \item{\code{mean_tp_out_cht}, \code{mean_fp_out_cht}, \code{mean_fn_out_cht}}{The same counts outside the CHT region.}
#'       \item{\code{mean_precision}, \code{mean_recall}, \code{mean_f1}}{Mean per-image \eqn{TP/(TP+FP)}, \eqn{TP/(TP+FN)}, and F1.}
#'       \item{\code{mean_ap}}{Mean per-image \eqn{TP/(TP+FP+FN)}; this is the average-precision convention of the inference results, not precision.}
#'       \item{\code{mean_precision_in_cht}, \code{mean_recall_in_cht}, \code{mean_f1_in_cht}, \code{mean_ap_in_cht}}{The same metrics computed from the counts inside the CHT region.}
#'       \item{\code{mean_precision_out_cht}, \code{mean_recall_out_cht}, \code{mean_f1_out_cht}, \code{mean_ap_out_cht}}{The same metrics computed from the counts outside the CHT region.}
#'       \item{\code{n_files}}{Number of sweep images averaged: 10 for \code{"keyence"} and 23 for \code{"chem_screen"}.}
#'     }
#'   }
#'   \item{\code{best_run}}{A data frame with 2 rows and 28 variables: the \code{summary_df} row with the highest \code{mean_f1} for each dataset.}
#'   \item{\code{best_run_df}}{A data frame with 33 rows and 24 variables: the per-image rows (at IoU threshold 0.5) for the best combination in each dataset, for the 10 Keyence and 23 Opera Phenix sweep images. Its columns are those of \code{cellpose_inf_best} without \code{num_workers} and \code{worker_idx}; \code{inst_seg_type} is \code{NA} in every row.}
#' }
#' @details
#' Derived from \code{cellpose_inf} by
#' \code{inst/data-raw/generalist_best_run_summaries.R}, replicating
#' \code{summarise_and_get_best_run_df()} and its Cellpose-SAM call site
#' previously in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there (as \code{cellpose_sam_summary <- cellpose_sam_res$summary_df}) by
#' \code{generalist_inference.R} and \code{sup_generalist_inf.R}.
#' \code{cellpose_inf} is not used directly anywhere else in that repo, so
#' once it is updated to consume \code{cellpose_sam_res} directly, the raw
#' \code{cellpose_inf} export can be retired. The sweep images are not the held-out images in the corresponding \code{*_inf_best} object.
#' @keywords datasets
"cellpose_sam_res"

#' Best-parameter-combination summary for StarDist inference sweeps
#'
#' Per-parameter-combination mean metrics from the StarDist inference sweep, the best combination for each dataset, and the per-image results behind that best combination.
#'
#' @format A list with 3 elements:
#' \describe{
#'   \item{\code{summary_df}}{A data frame with 846 rows and 35 variables: one row per parameter combination and dataset (576 for Keyence and 270 for Opera Phenix: two pretrained models, relative scale 0.25 to 1.5, and NMS and probability thresholds 0.2 to 0.5). The columns are the sweep parameters (\code{pretrained_model}, \code{normalize_low}, \code{normalize_high}, \code{rel_scale}, \code{stardist_base_scale}, \code{effective_scale}, \code{nms_thresh}, \code{prob_thresh}, \code{stardist_avg_diameter}, \code{estimated_dataset_diameter}, \code{crop_to_cht_bbox}, \code{cht_bbox_halo}; see \code{stardist_inf_best} for their meanings), \code{dataset}, and the metrics below, each a mean over the \code{n_files} sweep images of the per-image value (for example, \code{mean_f1} is the mean per-image F1).
#'     \describe{
#'       \item{\code{mean_tp}, \code{mean_fp}, \code{mean_fn}}{Mean per-image true positive, false positive, and false negative counts.}
#'       \item{\code{mean_tp_in_cht}, \code{mean_fp_in_cht}, \code{mean_fn_in_cht}}{The same counts inside the CHT region.}
#'       \item{\code{mean_tp_out_cht}, \code{mean_fp_out_cht}, \code{mean_fn_out_cht}}{The same counts outside the CHT region.}
#'       \item{\code{mean_precision}, \code{mean_recall}, \code{mean_f1}}{Mean per-image \eqn{TP/(TP+FP)}, \eqn{TP/(TP+FN)}, and F1.}
#'       \item{\code{mean_ap}}{Mean per-image \eqn{TP/(TP+FP+FN)}; this is the average-precision convention of the inference results, not precision.}
#'       \item{\code{mean_precision_in_cht}, \code{mean_recall_in_cht}, \code{mean_f1_in_cht}, \code{mean_ap_in_cht}}{The same metrics computed from the counts inside the CHT region.}
#'       \item{\code{mean_precision_out_cht}, \code{mean_recall_out_cht}, \code{mean_f1_out_cht}, \code{mean_ap_out_cht}}{The same metrics computed from the counts outside the CHT region.}
#'       \item{\code{n_files}}{Number of sweep images averaged: 10 for \code{"keyence"} and 23 for \code{"chem_screen"}.}
#'     }
#'   }
#'   \item{\code{best_run}}{A data frame with 2 rows and 35 variables: the \code{summary_df} row with the highest \code{mean_f1} for each dataset.}
#'   \item{\code{best_run_df}}{A data frame with 33 rows and 32 variables: the per-image rows (at IoU threshold 0.5) for the best combination in each dataset, for the 10 Keyence and 23 Opera Phenix sweep images. Its columns are those of \code{stardist_inf_best} without \code{num_workers}, \code{worker_idx}, and \code{stardist_gpu_memory_limit_mb}; \code{cellprob_threshold} and \code{inst_seg_type} are \code{NA} in every row.}
#' }
#' @details
#' Derived from \code{stardist_inf} by
#' \code{inst/data-raw/generalist_best_run_summaries.R}, replicating
#' \code{summarise_and_get_best_run_df()} and its StarDist call site
#' previously in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there (as \code{stardist_summary <- stardist_res$summary_df}) by
#' \code{generalist_inference.R} and \code{sup_generalist_inf.R}.
#' \code{stardist_inf} is not used directly anywhere else in that repo, so
#' once it is updated to consume \code{stardist_res} directly, the raw
#' \code{stardist_inf} export can be retired. The sweep images are not the held-out images in the corresponding \code{*_inf_best} object.
#' @keywords datasets
"stardist_res"

#' Best-parameter-combination summary for microSAM inference sweeps
#'
#' Per-parameter-combination mean metrics from the microSAM inference sweep, the best combination for each dataset, and the per-image results behind that best combination.
#'
#' @format A list with 3 elements:
#' \describe{
#'   \item{\code{summary_df}}{A data frame with 2689 rows and 32 variables: one row per parameter combination and dataset (1840 for Keyence and 849 for Opera Phenix, with relative scale 0.25 to 1, two tile shapes and halos, and automatic instance segmentation (\code{"ais"}) throughout). The columns are the sweep parameters (\code{rel_scale}, \code{tile_shape}, \code{halo}, \code{mode}, \code{center_distance_threshold}, \code{boundary_distance_threshold}, \code{foreground_threshold}, \code{distance_smoothing}, \code{foreground_smoothing}; see \code{microsam_inf_best} for their meanings), \code{dataset}, and the metrics below, each a mean over the \code{n_files} sweep images of the per-image value (for example, \code{mean_f1} is the mean per-image F1).
#'     \describe{
#'       \item{\code{mean_tp}, \code{mean_fp}, \code{mean_fn}}{Mean per-image true positive, false positive, and false negative counts.}
#'       \item{\code{mean_tp_in_cht}, \code{mean_fp_in_cht}, \code{mean_fn_in_cht}}{The same counts inside the CHT region.}
#'       \item{\code{mean_tp_out_cht}, \code{mean_fp_out_cht}, \code{mean_fn_out_cht}}{The same counts outside the CHT region.}
#'       \item{\code{mean_precision}, \code{mean_recall}, \code{mean_f1}}{Mean per-image \eqn{TP/(TP+FP)}, \eqn{TP/(TP+FN)}, and F1.}
#'       \item{\code{mean_ap}}{Mean per-image \eqn{TP/(TP+FP+FN)}; this is the average-precision convention of the inference results, not precision.}
#'       \item{\code{mean_precision_in_cht}, \code{mean_recall_in_cht}, \code{mean_f1_in_cht}, \code{mean_ap_in_cht}}{The same metrics computed from the counts inside the CHT region.}
#'       \item{\code{mean_precision_out_cht}, \code{mean_recall_out_cht}, \code{mean_f1_out_cht}, \code{mean_ap_out_cht}}{The same metrics computed from the counts outside the CHT region.}
#'       \item{\code{n_files}}{Number of sweep images averaged: 10 for \code{"keyence"} and 23 for \code{"chem_screen"}.}
#'     }
#'   }
#'   \item{\code{best_run}}{A data frame with 2 rows and 32 variables: the \code{summary_df} row with the highest \code{mean_f1} for each dataset.}
#'   \item{\code{best_run_df}}{A data frame with 33 rows and 31 variables: the per-image rows (at IoU threshold 0.5) for the best combination in each dataset, for the 10 Keyence and 23 Opera Phenix sweep images. Its columns are the same as those of \code{microsam_inf_best}; \code{cellprob_threshold} and \code{inst_seg_type} are \code{NA} in every row.}
#' }
#' @details
#' Derived from \code{microsam_inf} by
#' \code{inst/data-raw/generalist_best_run_summaries.R}, replicating
#' \code{summarise_and_get_best_run_df()} and its microSAM call site
#' previously in the \code{zf_im} analysis repo's \code{R/global_objects.R}.
#' Consumed there (as \code{ms_summary <- ms_sam_res$summary_df}) by
#' \code{generalist_inference.R} and \code{sup_generalist_inf.R}.
#' \code{microsam_inf} is not used directly anywhere else in that repo, so
#' once it is updated to consume \code{ms_sam_res} directly, the raw
#' \code{microsam_inf} export can be retired. The sweep images are not the held-out images in the corresponding \code{*_inf_best} object.
#' @keywords datasets
"ms_sam_res"

#' Dataset x dataset mean pairwise embedding cosine similarity matrix
#'
#' A square matrix of mean cosine similarity between all pairs of generalist
#' training/benchmark datasets, aggregated from the patch-by-patch CLIP
#' embedding similarities in \code{embed_cos_max} using \code{embed_raw} for
#' dataset membership.
#'
#' @format A numeric matrix, 13 x 13 (values 0.670 to 0.936, no \code{NA}), with
#'   identical row and column names in alphabetical order of the dataset family
#'   (the part of \code{embed_raw$key} before the \code{:}; \code{"chem_screen"}
#'   is recoded to \code{"opera_phenix"} for display, which does not change its
#'   position in the order). The matrix is symmetric.
#' @details
#' Each entry is the mean of the cosine similarities between every sampled patch
#' of the row dataset and every sampled patch of the column dataset (200 patches
#' per dataset, except \code{ctc} with 423, \code{embedseg} with 800 and
#' \code{livecell} with 1600). Sub-datasets are pooled within their family. The diagonal is the within-dataset mean and
#' includes each patch's similarity with itself (1) .
#' Diagonal values range from 0.800 to 0.936.
#'
#' Derived from \code{embed_raw} and \code{embed_cos_max} by
#' \code{inst/data-raw/gen_ds_similarity.R}.  It is used by the heatmap figure script
#' \code{gen_ds_heatmap_sh.R}, together with [dataset_hc].
#' @seealso [dataset_hc], [embed_cos_max], [embed_raw]
#' @keywords datasets
"dataset_sim_mat"

#' Average-linkage clustering of datasets by (1 - cosine similarity)
#'
#' An \code{hclust} object clustering the datasets in \code{dataset_sim_mat}
#' using average linkage on \code{1 - dataset_sim_mat} as the distance matrix.
#'
#' @format An object of class \code{hclust} for 13 observations, with
#'   \code{method = "average"} and \code{labels} identical to the row names of
#'   \code{dataset_sim_mat} (alphabetical, with \code{"opera_phenix"} in place
#'   of \code{"chem_screen"}). \code{$order} gives the leaf order used for the
#'   heatmap rows and columns, and \code{$height} the merge distances
#'   (\code{1 - similarity}).
#' @details
#' Derived from \code{dataset_sim_mat} by
#' \code{inst/data-raw/gen_ds_similarity.R}, as
#' \code{hclust(as.dist(1 - dataset_sim_mat), method = "average")}. Computed by
#' hand (rather than via \code{SummarizedHeatmap()}'s default Euclidean-distance
#' clustering) because clustering on \code{1 - cosine similarity} isn't one of
#' \code{stats::dist()}'s built-in distance methods. Because the diagonal of
#' \code{dataset_sim_mat} is not exactly 1, \code{as.dist()} ignores it and only
#' the off-diagonal entries are clustered. It is used by the heatmap figure
#' script \code{gen_ds_heatmap_sh.R}, which injects it into the
#' \code{SummarizedHeatmap} for the dendrogram and row/column order.
#' @seealso [dataset_sim_mat]
#' @keywords datasets
"dataset_hc"

#' U-Net pipeline latency by component, per dataset
#'
#' Single-image latency of the in-lab U-Net pipeline broken down by processing
#' component (CHT segmentation, CHT preprocessing, HSPC segmentation) for each
#' dataset, in seconds per full image.
#'
#' @format A tibble with 9 rows (3 datasets x 3 components) and 4 variables:
#' \describe{
#'   \item{\code{strategy}}{Character. \code{"own_method"} in every row.}
#'   \item{\code{dataset_name}}{Character. \code{"keyence"}, \code{"chem_screen"} (Opera Phenix), or \code{"combined"}.}
#'   \item{\code{latency_component}}{Factor with levels \code{"CHT segmentation"}, \code{"CHT preprocessing"}, \code{"HSPC segmentation"} (this order). CHT preprocessing follows CHT localization/segmentation and performs CHT-guided cropping, rotation and patch extraction before HSPC segmentation. It is distinct from input preparation for the CHT model.}
#'   \item{\code{component_latency_s}}{Numeric. Mean latency of the component in seconds per full image (\code{ms_per_full_img_equiv / 1000} from \code{own_method_latency_df}); HSPC values are the per-patch time scaled up to a whole image.}
#' }
#' @details
#' Built from the single-image subset of \code{own_method_latency_df}: CHT
#' segmentation rows at batch size 1, HSPC segmentation rows at batch size 16
#' (one image's patches at a time), and all preprocessing rows (no batch size).
#' Within each dataset and component, rows are averaged weighted by
#' \code{n_inputs}; for preprocessing this averages the two benchmark rows. The
#' values equal the \code{cht_ms}, \code{hspc_ms} and \code{prep_ms} columns of
#' \code{own_latency_wide}, divided by 1000. Other batch sizes in
#' \code{own_method_latency_df} (CHT 6; HSPC 32 to 224) are excluded, so that the
#' stacked components describe single-image latency; averaging all rows instead
#' would shift individual components by up to about 6\%. The \code{combined}
#' values are measured directly. The script falls back to the \code{n_inputs}-weighted mean of
#' keyence and chem_screen for CHT and preprocessing only if combined rows are
#' missing, and that fallback is not used. Rows with zero or missing latency are
#' dropped. Used by \code{unet_latency_decomp_plot.R}, which sums the three
#' components for each dataset in a stacked bar. Built by
#' \code{inst/data-raw/own_method_latency_components.R}.
#' @seealso [own_latency_wide], [own_method_latency_df]
#' @keywords datasets
"latency_f1_component_df"

#' Single-image U-Net pipeline latency by component, wide format
#'
#' Mean U-Net pipeline latency in milliseconds per full-image equivalent for
#' the single-image subset of runs (CHT at batch size 1, HSPC at batch size 16,
#' and preprocessing), with one column per component.
#'
#' @format A data frame with 3 rows and 4 variables:
#' \describe{
#'   \item{\code{dataset_name}}{One of \code{"keyence"}, \code{"chem_screen"}, \code{"combined"}.}
#'   \item{\code{cht_ms}}{CHT segmentation latency (ms).}
#'   \item{\code{hspc_ms}}{HSPC segmentation latency (ms).}
#'   \item{\code{prep_ms}}{CHT preprocessing (rotation and crop) latency (ms).}
#' }
#' @details
#' Derived from \code{own_method_latency_df} by
#' \code{inst/data-raw/own_method_latency_components.R}, replicating logic
#' previously computed in the \code{zf_im} analysis repo's
#' \code{R/figs/staging/latency_sgl_img_f1_scatter.R}. Consumed there to add
#' the U-Net CHT/preprocessing setup cost to generalist workflow latencies.
#' @keywords datasets
"own_latency_wide"

#' Generalist-model training settings read from run configuration files
#'
#' Training settings for the generalist baselines (Cellpose-SAM, microSAM,
#' StarDist), one row per method, dataset, and preprocessing variant, read from
#' each run's configuration files.
#'
#' @format A named list of six tibbles. Each per-method tibble has 9 rows (3
#'   datasets x 3 variants) and begins with the columns \code{method},
#'   \code{dataset} (\code{"keyence"}, \code{"chem_screen"}, \code{"combined"}),
#'   and \code{variant} (\code{"full_img"}, \code{"cht"}, \code{"patchwise"}).
#'   All settings columns are character except \code{geom_config_used}
#'   (logical).
#' \describe{
#'   \item{\code{shared_generalist_training_settings}}{2 columns (\code{setting},
#'     \code{value}), 9 rows: protocol text shared by all three methods (model
#'     selection on tuning-set F1 at IoU >= 0.5, evaluation interval, early
#'     stopping, final evaluation on the independent test set). Typed in, not
#'     read from the configuration files.}
#'   \item{\code{cellpose_sam_training_settings}}{9 x 19. Starting model,
#'     input channel, learning rate, weight decay, batch size, maximum epochs,
#'     evaluation interval, early-stopping patience (\code{early_stop_no_improve},
#'     epochs), CHT crop options (\code{crop_to_cht_bbox}, \code{cht_bbox_halo}),
#'     \code{geom_config_used}, the flow and cell-probability thresholds tested
#'     (semicolon-separated), the selected thresholds, and \code{min_size}.}
#'   \item{\code{micro_sam_training_settings}}{9 x 16. Backbone, input channel,
#'     patch size and shape, batch size, objects per batch, whether instance
#'     segmentation was trained, maximum epochs, evaluation interval,
#'     early-stopping patience, \code{geom_config_used}, and CHT crop options.}
#'   \item{\code{stardist_training_settings}}{9 x 13. Starting model,
#'     \code{pretrained}, input channel, augmenter, wrapper maximum epochs,
#'     evaluation interval and early-stopping patience (the \code{wrapper_*}
#'     columns), CHT crop options, and \code{geom_config_used}.}
#'   \item{\code{stardist_config_settings}}{9 x 31. The StarDist model
#'     configuration (\code{config.json} in the model directory): network
#'     architecture (\code{n_rays}, \code{grid}, U-Net depth, kernel size,
#'     filters, activation) and \code{train_*} settings (patch size, loss
#'     weights, epochs, steps per epoch, learning rate, batch size, and
#'     reduce-learning-rate schedule).}
#'   \item{\code{stardist_threshold_settings}}{9 x 6. The probability and
#'     non-maximum-suppression thresholds selected on the tuning set
#'     (\code{thresholds.json}) and \code{threshold_selection_metric}.}
#' }
#' @details
#' Built by \code{inst/data-raw/gen_train_hyperparam.R} from the
#' \code{run_config_json} paths in \code{gen_comp_pw_full_img_met_df} (one
#' distinct run per method, dataset, and variant), plus \code{config.json} and
#' \code{thresholds.json} in the StarDist model directories. Those files are on
#' network storage, and the model directory recorded in \code{run_config.json}
#' carries another user's home prefix, so the script re-roots it under the
#' \code{AI_Manuscript_Images} folder; it cannot be rebuilt without the share.
#' A value of \code{NA} means the setting is not recorded for that run (for
#' example CHT crop options in runs without CHT cropping). Values that vary
#' across runs include batch size (2 or 4 for Cellpose-SAM and microSAM) and
#' the selected thresholds; several defaults are constant across all runs.
#' Used by \code{gen_train_hyperparam_table_df}.
#' @seealso [gen_train_hyperparam_table_df], [gen_comp_pw_full_img_met_df]
#' @keywords datasets
"generalist_training_settings"

#' Generalist-model training hyperparameter summary table
#'
#' The five-row hyperparameter summary of the generalist baselines used for the
#' supplementary training-settings table.
#'
#' @format A tibble with 5 rows and 4 character columns: \code{Setting}
#'   (starting model, training patch/input size, batch size, learning rate,
#'   weight decay) and one column each for \code{Cellpose-SAM}, \code{microSAM},
#'   and \code{StarDist}. Cells may contain markdown (backticks for model names)
#'   and Unicode superscripts for scientific notation.
#' @details
#' Built by \code{inst/data-raw/gen_train_hyperparam.R}. Cellpose-SAM batch size
#' (a range over 2 and 4), microSAM batch size (a range over 2 and 4),
#' Cellpose-SAM learning rate, and Cellpose-SAM weight decay are taken from
#' \code{generalist_training_settings}. The remaining cells are typed in: the
#' starting models, the input sizes, the StarDist batch size (8, matching
#' \code{config.json}), the StarDist learning rate (3e-4, matching
#' \code{config.json}), and the microSAM learning rate (1e-5) and weight decay
#' (1e-2). The microSAM learning rate and weight decay are labeled defaults and
#' are not recorded in the configuration files, so they were not checked here.
#' microSAM uses an initial learning rate of 1e-5 (0.00001) and AdamW
#' weight decay of 1e-2 (0.01). These are the defaults for microSAM 1.6.2
#' and PyTorch 2.7.1, listed in \code{envs/micro-sam_env.yml}, and are
#' not overridden in \code{python/experiments/micro_sam/ms_train.py}.
#' The default \code{ReduceLROnPlateau} scheduler adjusts the learning
#' rate during training (\code{mode="min", factor=0.9, patience=3}).
#' @seealso [generalist_training_settings]
#' @keywords datasets
"gen_train_hyperparam_table_df"
