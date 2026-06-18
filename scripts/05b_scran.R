library(Seurat)
library(SingleCellExperiment)
library(scran)
library(scuttle)

obj <- readRDS(
  "seurat_objects/filtered.rds"
)

set.seed(123)

cells_keep <- sample(
  colnames(obj),
  20000
)

obj <- subset(
  obj,
  cells = cells_keep
)

sce <- as.SingleCellExperiment(obj)

clusters <- quickCluster(
  sce,
  min.size = 100
)

sce <- computeSumFactors(
  sce,
  clusters = clusters
)

sce <- logNormCounts(sce)

obj[["scran"]] <- CreateAssayObject(
  data = logcounts(sce)
)

DefaultAssay(obj) <- "scran"

obj <- FindVariableFeatures(
  obj,
  nfeatures = 2000
)

obj <- ScaleData(
  obj,
  features = VariableFeatures(obj)
)

saveRDS(
  obj,
  "seurat_objects/scran.rds"
)