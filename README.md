# zfcht.cellcounter.datapkg

Curated R datasets for benchmarking automated counts of fluorescent hematopoietic stem and progenitor cells in the zebrafish caudal hematopoietic tissue (CHT). They cover image characteristics, tissue segmentation, cell detection and counts, agreement between annotators, and training and inference runtimes.

**Install the data package from the supplied R source tarball (`.tar.gz`).** The datasets are distributed inside that archive. The GitHub repository intentionally omits the data files and hosts the package metadata, dataset documentation, and preparation scripts. A Git clone or GitHub-generated source archive can therefore install with an empty dataset catalog.

## Install the manuscript data

The manuscript review bundle includes `zfcht.cellcounter.datapkg_1.0.0.tar.gz`, which contains 49 datasets. If you have only the repository, request the manuscript tarball from Bradley Blaser at bradley.blaser@osumc.edu.

From an R session in the directory containing the tarball, run the following command. If you saved it elsewhere, use its full path. The data package requires R 3.5 or later and declares no additional package dependencies.

```r
install.packages("zfcht.cellcounter.datapkg_1.0.0.tar.gz",
                 repos = NULL, type = "source")
```

## Reproduce the manuscript figures and tables

After installing the data tarball, open the companion `zf_im` project and follow its README for the plotting dependencies and build commands. Its setup script loads the installed datasets through `projectData`. The figure and table scripts write to `outputs/figures/` and `outputs/tables/` by default. [Manuscript figure and table instructions](https://github.com/blaserlab/zf_im#readme)

## Data provenance and related software

Dataset descriptions are maintained in `R/data.R` and installed as R help pages. The scripts in `inst/data-raw/` document how the packaged objects were prepared and are intended for inspection only. Some use lab storage or the Python analysis environment and are not necessarily executable on another machine. The tarball includes their processed outputs.

| Task | Repository |
|---|---|
| Reproduce manuscript figures | [zf_im](https://github.com/blaserlab/zf_im) |
| Count cells in new microscopy images | [zf_cht_cell_counter](https://github.com/blaserlab/zf_cht_cell_counter) |
| Inspect preprocessing, training, inference, and evaluation workflows | [zf_cht_cell_counter_project](https://github.com/blaserlab/zf_cht_cell_counter_project) |
