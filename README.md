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
package → `zf_im` figures and tables**. 

## Installation

The package requires **R >= 3.5** and w/o additional package dependencies.

### Install from GitHub

Run in R:

```r
install.packages("remotes") # only one time
remotes::install_github("x-vesco/zfcht.cellcounter.datapkg")
```

### Install from a local checkout

Run in a terminal:

```bash
git clone https://github.com/x-vesco/zfcht.cellcounter.datapkg.git
cd zfcht.cellcounter.datapkg
R CMD INSTALL .
```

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

## Use with `zf_im`

Follow the [`zf_im` README](https://github.com/x-vesco/zf_im#readme) for the full
reporting workflow. Its current manuscript sources are
`R/figs/figs_composition/` and `R/figs/tables_composition/`.
