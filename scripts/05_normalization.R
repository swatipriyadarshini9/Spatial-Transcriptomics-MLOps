library(Seurat)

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

obj <- NormalizeData(obj)

obj <- FindVariableFeatures(
  obj,
  selection.method = "vst",
  nfeatures = 2000
)

obj <- ScaleData(
  obj,
  features = VariableFeatures(obj)
)

saveRDS(
  obj,
  "seurat_objects/standard.rds"
)
