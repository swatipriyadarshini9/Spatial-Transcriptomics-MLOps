#!/bin/bash
set -e

echo "Running scran Workflow"

Rscript scripts/01_load_data.R
Rscript scripts/02_qc.R
Rscript scripts/03_violin_plot.R
Rscript scripts/04_filter_cells.R
Rscript scripts/05b_scran.R
Rscript scripts/06b_pcascran.R
Rscript scripts/07b_clusteringscran.R
Rscript scripts/08b_markersscran.R
Rscript scripts/09b_annotationscran.R
Rscript scripts/10b_visualizationscran.R

echo "scran workflow complete"
