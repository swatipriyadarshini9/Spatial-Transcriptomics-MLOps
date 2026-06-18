library(Seurat)

expr <- Read10X_h5(
  "raw_data/segmented_outputs/filtered_feature_cell_matrix.h5"
)

obj <- CreateSeuratObject(
  counts = expr,
  project = "VisiumHD"
)

print(obj)

saveRDS(
  obj,
  "seurat_objects/raw.rds"
)
