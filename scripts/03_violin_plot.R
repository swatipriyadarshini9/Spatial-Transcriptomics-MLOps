library(Seurat)

obj <- readRDS(
  "seurat_objects/qc_metrics.rds"
)

png(
  "results/qc_violin.png",
  width=2000,
  height=1200,
  res=200
)

VlnPlot(
  obj,
  features=c(
    "nFeature_RNA",
    "nCount_RNA",
    "percent.mt"
  ),
  pt.size=0.1
)

dev.off()
