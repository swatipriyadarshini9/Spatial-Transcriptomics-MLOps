library(Seurat)

INPUT_FILE <- "seurat_objects/scran.rds"

obj <- readRDS(INPUT_FILE)

obj <- RunPCA(
  obj,
  npcs = 50,
  verbose = FALSE
)

saveRDS(
  obj,
  "seurat_objects/pcascran.rds"
)
