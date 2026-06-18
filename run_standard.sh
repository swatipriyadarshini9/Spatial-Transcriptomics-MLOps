#!/bin/bash
set -e

echo "Running Standard Seurat Workflow"

Rscript scripts/01_load_data.R
Rscript scripts/02_qc.R
Rscript scripts/03_violin_plot.R
Rscript scripts/04_filter_cells.R
Rscript scripts/05_normalization.R
Rscript scripts/06_pca.R
Rscript scripts/07_clustering.R
Rscript scripts/08_markers.R
Rscript scripts/09_annotation.R
Rscript scripts/10_visualization.R

echo "Standard workflow complete"