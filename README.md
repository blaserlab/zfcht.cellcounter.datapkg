# zfcht.cellcounter.datapkg

Curated R data objects for the **Zebrafish CHT Cell Counter project**, which
uses computer vision to segment the caudal hematopoietic tissue (CHT) and count
fluorescent cells in zebrafish microscopy images. This package stores processed
results and analysis inputs used by the manuscript reporting workflow.

## How the repositories fit together

| Repository | Role |
|---|---|
| [`zf_cht_cell_counter`](https://github.com/x-vesco/zf_cht_cell_counter) | Maintained cell-counting pipeline and command documentation. Start here to count cells in your own images. |
| [`zf_cht_cell_counter_project`](https://github.com/x-vesco/zf_cht_cell_counter_project) | Research workflows for preprocessing, training, inference, evaluation, and generalist-model comparisons. |
| **`zfcht.cellcounter.datapkg` (this repository)** | Curated results and data-object documentation consumed by downstream R analyses. |
| [`zf_im`](https://github.com/x-vesco/zf_im) | Current manuscript figure and table generation, including composition, styling, and export. |

The workflow is: **images and experiments → processed results → this data
package → `zf_im` figures and tables**. The research project's older R/R Markdown
analyses are intermediate work; its README identifies them as outside the final
manuscript. Use `zf_im` for the current manuscript outputs.

## Before installing: obtain the data

**A GitHub checkout alone does not currently include the datasets.** The tracked
`data` entry is a symbolic link to:

```text
/workspace/rst/shared_data_objects/zfcht.cellcounter.datapkg.data/
```

The underlying `.rda` files are ignored by Git. The target must be populated
with the curated data from the project maintainers, or the data link must be
adapted locally to an existing copy, **before installing the package**. There
is no dataset download or automatic data-restoration command documented here.
Do not assume that a successful installation means the data are available.

If you do not have the curated objects, you can still inspect their documentation
in [`R/data.R`](R/data.R) and [`man/`](man/), but data analysis and manuscript
reproduction remain blocked. Regenerating the objects also requires the original
experiment outputs and lab-specific paths referenced in `inst/data-raw/`.

## Maintainers: include the datasets in GitHub installations

To make `remotes::install_github()` include the data on other machines, commit
**real files under a real `data/` directory**, rather than the external symlink.
Run the following on a machine that already has the curated files. These steps
have not been run in this checkout because the external data are unavailable.

1. Confirm that you can redistribute the selected datasets and that they contain
   no private information. Copy only the curated package objects, not raw images
   or entire experiment directories.
2. From the repository root, replace the link with a directory. First set
   `curated_data` to the existing directory containing the actual `.rda` files:

   ```bash
   curated_data=/absolute/path/to/curated/data
   # Stop unless the source exists and contains the expected files.
   test -d "$curated_data" || exit 1
   find "$curated_data" -maxdepth 1 -type f -name '*.rda' -print
   # Proceed only after confirming the file list above.
   test -L data || exit 1
   # Remove only the link; its external target is left intact.
   unlink data
   mkdir data
   cp "$curated_data"/*.rda data/
   ```

   If your files use `.Rda` or `.RData`, adapt the copy pattern to that exact
   extension. For `data()` to work, these must be files written by R's `save()`
   (for example, `save(my_dataset, file = "data/my_dataset.rda")`), not
   `saveRDS()` files renamed to `.rda`. Preserve the object names documented in
   `R/data.R` and `man/`.
3. Allow these files through `.gitignore`. Keep the general `*.rda` rule for
   generated outputs, and append these exceptions **after all existing rules**:

   ```gitignore
   # Ship curated package datasets.
   !/data/*.rda
   !/data/*.Rda
   !/data/*.RData
   ```

4. Stage and inspect the result:

   ```bash
   git add .gitignore data
   git diff --cached --stat
   git ls-files --stage -- data
   ```

   The staged `data` symlink (mode `120000`) should be replaced by entries such
   as `data/my_dataset.rda` (mode `100644`). If only the symlink appears, the
   dataset bytes are still not tracked. GitHub rejects individual files larger
   than 100 MiB; inspect sizes before pushing. Do not substitute Git LFS pointers
   and assume a standard R GitHub installation will retrieve the data.
5. Build and install the source archive, using the version printed by the build:

   ```bash
   R CMD build .
   # Replace VERSION with the version in the generated archive filename.
   tar -tzf zfcht.cellcounter.datapkg_VERSION.tar.gz
   R CMD INSTALL zfcht.cellcounter.datapkg_VERSION.tar.gz
   R CMD check --no-manual zfcht.cellcounter.datapkg_VERSION.tar.gz
   ```

   Confirm that the archive listing includes `data/` and the intended data files.
   In a fresh R session, run the dataset-loading example below and inspect the
   expected objects. Resolve the existing package metadata/help errors reported
   by checking before treating this as a validated release.
6. Commit and push the staged changes. Verify the files appear under `data/` on
   GitHub, then install the pushed branch or commit in a clean R library and
   repeat the dataset-loading check. Update the prerequisite section above only
   after confirming that a fresh GitHub installation includes the data.

Committing the README alone does not upload datasets. The external files must
be copied, tracked, committed, and pushed on a machine that has them.

## Installation

The package declares **R >= 3.5** and no additional package dependencies.
Data-preparation scripts and `zf_im` require their own dependencies; this minimum
R version is not a compatibility guarantee for those separate workflows.

### From a local checkout (recommended when supplying the external data)

```bash
git clone https://github.com/x-vesco/zfcht.cellcounter.datapkg.git
cd zfcht.cellcounter.datapkg

# First make sure data/ resolves to the curated dataset directory.
ls data/
R CMD INSTALL .
```

Reinstall after updating the curated objects so the installed package contains
the current data.

### From GitHub

For a system where the checkout's external data target is already available:

```r
install.packages("remotes") # once
remotes::install_github("x-vesco/zfcht.cellcounter.datapkg")
```

This installs the package; it does not fetch the missing external datasets.
The `zf_im` README also links the `blaserlab/zfcht.cellcounter.datapkg`
repository. Commands here target this `x-vesco` repository; confirm which data
revision your manuscript analysis needs before switching between copies.

## Load and inspect datasets

```r
library(zfcht.cellcounter.datapkg)

# Check that installation actually included data.
available <- data(package = "zfcht.cellcounter.datapkg")$results
print(available)
stopifnot(nrow(available) > 0L)

# Load one documented dataset explicitly (LazyData is false).
data("full_pipeline_validation_inst_metrics",
     package = "zfcht.cellcounter.datapkg")
head(full_pipeline_validation_inst_metrics)
str(full_pipeline_validation_inst_metrics)

# Read column descriptions and provenance.
help("full_pipeline_validation_inst_metrics",
     package = "zfcht.cellcounter.datapkg")
```

If the catalog is empty or `data()` cannot find the object, check the external
`data/` target and reinstall. The documented validation-metrics object contains
instance-comparison counts, precision, recall, F1, IoU, method, and dataset
labels. Other documented objects cover dataset characteristics, inter-annotator
agreement, model comparisons, training settings, and runtime/throughput results.
See [`man/`](man/) for the available documentation; documentation alone does not
establish that an object was bundled in an installation.

## Use with `zf_im`

Follow the [`zf_im` README](https://github.com/x-vesco/zf_im#readme) for the full
reporting workflow. Its current manuscript sources are
`R/figs/figs_composition/` and `R/figs/tables_composition/`.

1. Clone `zf_im` and open `zf_im.Rproj`, or start R in that checkout's root.
2. Install the packages loaded in
   [`R/dependencies.R`](https://github.com/x-vesco/zf_im/blob/main/R/dependencies.R).
   These include lab packages as well as plotting and analysis dependencies;
   installing this data package alone does not install them. `zf_im`'s
   `library_catalogs/` records historical package versions.
3. Make this data-package checkout and its curated objects available locally.
   In your local `zf_im` setup, adapt the `project_data()` call in
   `R/dependencies.R` to your checkout. It currently uses:

   ```r
   project_data("~/network/X/Labs/Blaser/share/resources/datapkg/zfcht_ai_imaging_datapkg")
   ```

   This helper comes from `blaseRdata`. Merely installing and attaching the
   package does not replace this path-based loading step. Data objects must be
   loaded before `R/configs.R`, which computes derived analysis objects.
4. Define your output paths in `zf_im`'s git-ignored `R/local_configs.R`:

   ```r
   figs_out <- "/absolute/path/to/manuscript/figures"
   tables_out <- "/absolute/path/to/manuscript/tables"
   ```

   Ensure the output locations are writable. `R/configs.R` creates the local
   configuration file if absent and sources it at the end.
5. From the **`zf_im` root**, run:

   ```r
   source("R/figs/save_all_figs_and_tables.R")
   ```

The entry point loads dependencies, data, configuration, and export helpers,
then sources current figure compositions and an explicit list of table
compositions. Outputs are saved under `figs_out` and `tables_out`. Supplementary
Table S6 is maintained separately in Excel. Poster, thesis, and retired staging
scripts are outside the current manuscript build.

To rebuild just one output after preparing the same dependencies and data:

```r
# Run from the zf_im checkout, not the data-package checkout.
source("R/dependencies.R")
source("R/configs.R")
source("R/figs/helper_fxns/source_gt_helper.R")
source("R/figs/helper_fxns/mysave.R")
source("R/figs/figs_composition/fig_3_panel.R")
# Or: source("R/figs/tables_composition/sup_table_1.R")
```

## Repository layout and development

| Path | Contents |
|---|---|
| `R/data.R` | Roxygen dataset descriptions, fields, and provenance. |
| `man/` | Generated R help pages for the documented objects. |
| `data` | External curated-data directory link; see the prerequisite above. |
| `inst/data-raw/` | Data preparation/import scripts with external inputs and lab paths. |
| `library_catalogs/` | Historical analysis-library inventory, not an install lockfile. |
| `NEWS.md` | Dataset and package change history. |

Inspect data-preparation scripts and their inputs before running them; they are
not a portable installation script or a required step for consumers who already
have the curated objects. Some also depend on the Python counter environment
through `reticulate`.

For package validation, run `R CMD build .`, then `R CMD check --no-manual` on
the generated source archive. There is no automated test suite in this checkout.
At the revision used to prepare this README, local installation and package
loading succeeded, but the missing external data produced an empty dataset
catalog. `R CMD build` failed while copying the unresolved `data` link.
Checking the source directory also failed on missing `Author` and
`Maintainer` fields derived from the current `Authors@R` metadata, and installation
reported malformed help markup in `man/microsam_inf.Rd`. These are separate from
installing R or obtaining the data; the full manuscript build has not been
validated on a fresh checkout without the external inputs.
