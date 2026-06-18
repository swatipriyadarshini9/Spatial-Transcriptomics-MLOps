options(repos = c(
  CRAN = "https://cloud.r-project.org"
))

install.packages("Seurat")
install.packages("hdf5r")

if (!require("BiocManager"))
    install.packages("BiocManager")

BiocManager::install(c(
    "SingleCellExperiment",
    "scran",
    "scuttle",
    "SingleR",
    "celldex",
    "glmGamPoi"
))


