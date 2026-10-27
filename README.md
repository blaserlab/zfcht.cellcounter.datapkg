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

## Installation

The package requires **R >= 3.5** and declares no additional package dependencies.
Curated datasets are stored as R data files in `data/` and are installed with the
package. Data-preparation scripts and `zf_im` have their own dependencies.

### Install from GitHub

Run in R:

```r
install.packages("remotes") # once
remotes::install_github("x-vesco/zfcht.cellcounter.datapkg")
```

### Install from a local checkout

Run in a terminal:

```bash
git clone https://github.com/x-vesco/zfcht.cellcounter.datapkg.git
cd zfcht.cellcounter.datapkg
R CMD INSTALL .
```

Reinstall after updating the curated objects in `data/` so your installed package
contains the current data. The commands here target the `x-vesco` repository;
confirm which revision your manuscript analysis needs.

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

If the catalog is empty or `data()` cannot find the object, confirm that the
selected repository revision contains the expected files in `data/`, then
reinstall the package. The documented validation-metrics object contains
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
| `data/` | Curated R data files installed with the package. |
| `inst/data-raw/` | Data preparation/import scripts with external inputs and lab paths. |
| `library_catalogs/` | Historical analysis-library inventory, not an install lockfile. |
| `NEWS.md` | Dataset and package change history. |

Inspect data-preparation scripts and their inputs before running them; they are
not a portable installation script or a required step for consumers who already
have the curated objects. Some also depend on the Python counter environment
through `reticulate`.

For package validation, run `R CMD build .`, then `R CMD check --no-manual` on
the generated source archive. There is no automated test suite in this checkout.
When adding or updating datasets, save the documented objects into `data/` with
R's `save()` function, ensure the files are tracked by Git, and verify they are
included in the source archive. After installing the archive, run the loading
example above to confirm that the expected objects are available.
