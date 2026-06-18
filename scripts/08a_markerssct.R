library(Seurat)

obj <- readRDS(
  "seurat_objects/clusteredsct.rds"
)

markers <- FindAllMarkers(
  obj,
  only.pos = TRUE,
  min.pct = 0.25,
  logfc.threshold = 0.25
)

write.csv(
  markers,
  "results/markers_sct.csv",
  row.names = FALSE
)