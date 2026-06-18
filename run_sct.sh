#!/bin/bash
set -e

echo "Running SCTransform Workflow"

Rscript scripts/01_load_data.R
Rscript scripts/02_qc.R
Rscript scripts/03_violin_plot.R
Rscript scripts/04_filter_cells.R
Rscript scripts/05a_sct.R
Rscript scripts/06a_pcasct.R
Rscript scripts/07a_clusteringsct.R
Rscript scripts/08a_markerssct.R
Rscript scripts/09a_annotationsct.R
Rscript scripts/10a_visualizationsct.R

echo "SCTransform workflow complete"