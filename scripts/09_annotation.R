library(Seurat)
library(SingleR)
library(celldex)

obj <- readRDS(
  "seurat_objects/clustered.rds"
)

ref <- HumanPrimaryCellAtlasData()

pred <- SingleR(
  test = GetAssayData(obj, assay = "RNA", layer = "data"),
  ref = ref,
  labels = ref$label.main
)

obj$CellType <- pred$labels

saveRDS(
  obj,
  "seurat_objects/annotated.rds"
)
