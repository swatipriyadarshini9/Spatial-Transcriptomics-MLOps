library(Seurat)

obj <- readRDS(
  "seurat_objects/qc_metrics.rds"
)

obj <- subset(
  obj,
  subset =
    nFeature_RNA > 200 &
    nFeature_RNA < 6000 &
    percent.mt < 15
)

saveRDS(
  obj,
  "seurat_objects/filtered.rds"
)
