# VisiumHD Spatial Transcriptomics Analysis Pipeline

## Overview

This project implements an end-to-end spatial transcriptomics workflow for processing and analyzing 10x Genomics Visium HD data using R and Seurat. The pipeline performs quality control, filtering, normalization, dimensionality reduction, clustering, marker gene discovery, automated cell type annotation, and visualization.

In addition to biological analysis, the project emphasizes reproducibility through Git, Docker, and GitHub Actions.

---

## Objectives

* Process raw Visium HD spatial transcriptomics outputs.
* Perform rigorous quality control and filtering.
* Compare multiple normalization strategies:

  * Standard Seurat LogNormalize
  * SCTransform (glmGamPoi)
  * scran deconvolution normalization
* Identify spatially distinct cellular populations.
* Detect cluster-specific marker genes.
* Perform automated cell type annotation using SingleR.
* Generate publication-style visualizations.
* Create a reproducible and portable bioinformatics workflow.

---

## Dataset

Input data consists of Visium HD outputs including:

* Feature slice matrices
* Molecule information
* Barcode mappings
* QC metrics
* Spatial metadata

Large raw data files are excluded from the repository to reduce repository size.

---

## Workflow

### 1. Data Loading

* Import Visium HD data
* Create Seurat object
* Store count matrices and metadata

Script:

* `01_load_data.R`

---

### 2. Quality Control

Quality metrics calculated:

* Number of detected genes
* Total UMI counts
* Mitochondrial percentage

Script:

* `02_qc.R`

Output:

* QC metrics summary

---

### 3. QC Visualization

Generated violin plots for:

* nFeature_RNA
* nCount_RNA
* percent.mt

Script:

* `03_violin_plot.R`

Output:

* `results/qc_violin.png`

---

### 4. Cell Filtering

Removal of:

* Low-quality spots
* Potential artifacts
* Extreme outliers

Script:

* `04_filter_cells.R`

---

### 5. Normalization Strategies

#### A. Standard Seurat Normalization

Workflow:

* LogNormalize
* Variable feature selection
* Scaling

Script:

* `05_normalization.R`

---

#### B. SCTransform

Workflow:

* Variance stabilization
* Negative binomial modeling
* glmGamPoi backend

Script:

* `05a_sct.R`

---

#### C. scran Normalization

Workflow:

* Deconvolution-based size factor estimation
* Log-normalization
* Seurat integration

Script:

* `05b_scran.R`

---

### 6. Dimensionality Reduction

Performed:

* PCA

Scripts:

* `06_pca.R`
* `06a_pcasct.R`
* `06b_pcascran.R`

---

### 7. Clustering

Performed:

* Neighbor graph construction
* Graph-based clustering
* UMAP embedding

Scripts:

* `07_clustering.R`
* `07a_clusteringsct.R`
* `07b_clusteringscran.R`

---

### 8. Marker Gene Discovery

Cluster-specific markers identified using:

* Wilcoxon Rank Sum Test

Scripts:

* `08_markers.R`
* `08a_markerssct.R`
* `08b_markersscran.R`

Outputs:

* Marker tables
* Top marker genes per cluster

---

### 9. Cell Type Annotation

Automated annotation performed using:

* SingleR
* Human Primary Cell Atlas reference

Scripts:

* `09_annotation.R`
* `09a_annotationsct.R`
* `09b_annotationscran.R`

---

### 10. Visualization

Generated:

* UMAP cluster plots
* UMAP cell-type plots
* Violin plots
* Marker heatmaps

Scripts:

* `10_visualization.R`
* `10a_visualizationsct.R`
* `10b_visualizationscran.R`

Outputs stored in:

`results/`

---

## Results

Generated outputs include:

* UMAP visualizations
* Cluster assignments
* Cell type annotations
* Marker gene tables
* Heatmaps
* QC plots

Example outputs:

* `umap_clusters.png`
* `umap_celltypes.png`
* `violin_nCountRNA.png`
* `marker_heatmap.pdf`
* `markers.csv`

---

## Technologies Used

### Bioinformatics

* Seurat
* SCTransform
* scran
* SingleR
* celldex
* glmGamPoi

### Programming

* R

### Reproducibility

* Git
* GitHub
* Docker
* GitHub Actions

---

## Repository Structure

```text
.
├── .github/workflows/
├── raw_data/
├── scripts/
├── results/
├── seurat_objects/
├── Dockerfile
├── requirements.txt
├── README.md
└── .gitignore
```

---

## Key Learning Outcomes

This project demonstrates:

* Spatial transcriptomics analysis
* Single-cell data preprocessing
* Normalization method comparison
* Cell type annotation
* Reproducible research practices
* Workflow automation
* Containerized bioinformatics pipelines
* Version control using Git

---

## Future Improvements

* Spatially variable gene analysis
* Cell-cell interaction analysis
* Deep learning-based spatial prediction
* Graph Neural Networks for spatial domains
* Interactive Streamlit dashboard
* Automated reporting
* Cloud deployment
* MLOps integration

---

## Author

Swati Priyadarshini

MSc Bioinformatics

Focused on spatial biology, computational genomics, AI/ML, and reproducible bioinformatics workflows.
