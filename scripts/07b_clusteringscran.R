library(Seurat)

obj <- readRDS(
  "seurat_objects/pcascran.rds"
)

obj <- FindNeighbors(
  obj,
  dims = 1:30
)

obj <- FindClusters(
  obj,
  resolution = 0.5
)

obj <- RunUMAP(
  obj,
  dims = 1:30
)

saveRDS(
  obj,
  "seurat_objects/clusteredscran.rds"
)
