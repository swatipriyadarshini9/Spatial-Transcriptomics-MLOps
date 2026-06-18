library(Seurat)
library(SingleR)
library(celldex)

obj <- readRDS(
  "seurat_objects/clusteredscran.rds"
)

ref <- HumanPrimaryCellAtlasData()

pred <- SingleR(
  test = GetAssayData(
    obj,
    assay = "scran",
    layer = "data"
  ),
  ref = ref,
  labels = ref$label.main
)

obj$CellType <- pred$labels

saveRDS(
  obj,
  "seurat_objects/annotated_scran.rds"
)
