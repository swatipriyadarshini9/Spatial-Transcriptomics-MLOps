library(Seurat)

obj <- readRDS(
  "seurat_objects/clustered.rds"
)

markers <- FindAllMarkers(
  obj,
  only.pos = TRUE,
  min.pct = 0.25,
  logfc.threshold = 0.25
)

write.csv(
  markers,
  "results/markers.csv",
  row.names = FALSE
)