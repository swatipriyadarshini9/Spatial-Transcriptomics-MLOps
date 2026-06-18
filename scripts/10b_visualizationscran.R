library(Seurat)
library(ggplot2)
library(dplyr)

obj <- readRDS(
  "seurat_objects/annotated_scran.rds"
)

png(
  "results/umap_clusters_scran.png",
  width = 2000,
  height = 1500,
  res = 200
)

print(
  DimPlot(
    obj,
    reduction = "umap",
    label = TRUE
  )
)

dev.off()

png(
  "results/umap_celltypes_scran.png",
  width = 2000,
  height = 1500,
  res = 200
)

print(
  DimPlot(
    obj,
    reduction = "umap",
    group.by = "CellType"
  )
)

dev.off()

png(
  "results/violin_nCountRNA_scran.png",
  width = 2000,
  height = 1500,
  res = 200
)

print(
  VlnPlot(
    obj,
    features = "nCount_RNA"
  )
)

dev.off()

markers <- read.csv(
  "results/markers.csv"
)

top10 <- markers %>%
  group_by(cluster) %>%
  slice_max(avg_log2FC, n = 10)

pdf(
  "results/marker_heatmap_scran.pdf",
  width = 12,
  height = 10
)

print(
  DoHeatmap(
    obj,
    features = unique(top10$gene)
  )
)

dev.off()
