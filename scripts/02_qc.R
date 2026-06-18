library(Seurat)

obj <- readRDS(
  "seurat_objects/raw.rds"
)

obj[["percent.mt"]] <-
  PercentageFeatureSet(
    obj,
    pattern="^MT-"
  )

saveRDS(
  obj,
  "seurat_objects/qc_metrics.rds"
)
