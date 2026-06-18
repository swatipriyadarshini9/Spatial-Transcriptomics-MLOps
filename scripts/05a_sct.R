library(Seurat)
library(glmGamPoi)
library(future)

plan("sequential")
options(future.globals.maxSize = 8 * 1024^3)

obj <- readRDS("seurat_objects/filtered.rds")

set.seed(123)

cells <- sample(colnames(obj), 20000)

obj <- subset(obj, cells = cells)

obj <- SCTransform(
  obj,
  method = "glmGamPoi",
  ncells = 3000,
  variable.features.n = 2000,
  conserve.memory = TRUE,
  return.only.var.genes = TRUE,
  do.correct.umi = FALSE,
  verbose = TRUE
)

saveRDS(
  obj,
  "seurat_objects/sct_subset20k.rds",
  compress = "xz"
)