# VisiumHD Spatial Transcriptomics — Analysis Pipeline & MLOps Platform

End-to-end project that takes 10x Genomics Visium HD spatial transcriptomics data from raw counts to annotated cell types in R/Seurat, and then wraps a Python machine learning pipeline around it with experiment tracking, testing, containerization, workflow orchestration, and continuous integration.

The repository is deliberately split into two halves that share one reproducibility story:

| Half | Purpose | Stack |
|------|---------|-------|
| Bioinformatics analysis | QC, normalization, clustering, marker discovery, annotation | R, Seurat, SCTransform, scran, SingleR |
| MLOps platform | Train, track, test, serve, orchestrate, and automate a classifier | Python, scikit-learn, MLflow, FastAPI, Nextflow, Docker, GitHub Actions |

---

## Table of Contents

- [Architecture](#architecture)
- [Part 1 — Spatial Transcriptomics Analysis (R / Seurat)](#part-1--spatial-transcriptomics-analysis-r--seurat)
- [Part 2 — Machine Learning Pipeline (Python)](#part-2--machine-learning-pipeline-python)
- [Experiment Tracking with MLflow](#experiment-tracking-with-mlflow)
- [Model Serving with FastAPI](#model-serving-with-fastapi)
- [Workflow Orchestration with Nextflow](#workflow-orchestration-with-nextflow)
- [Containerization with Docker](#containerization-with-docker)
- [Testing](#testing)
- [CI/CD with GitHub Actions](#cicd-with-github-actions)
- [Quickstart](#quickstart)
- [Repository Structure](#repository-structure)
- [Reproducibility Notes](#reproducibility-notes)
- [Results](#results)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Architecture

```text
        Visium HD raw outputs
                 │
                 ▼
   ┌──────────────────────────────┐
   │  R / Seurat analysis         │   scripts/01..10*.R
   │  QC → filter → normalize     │   run_standard.sh
   │  → PCA → cluster → markers   │   run_sct.sh
   │  → SingleR annotation        │   run_scran.sh
   └──────────────┬───────────────┘
                  │  results/ (plots, marker tables)
                  ▼
   ┌──────────────────────────────┐
   │  Python ML pipeline          │   pipeline/
   │  ingest → preprocess →       │   train_pipeline.py
   │  feature select → train      │
   └──────────────┬───────────────┘
                  │
        ┌─────────┼──────────┬───────────────┐
        ▼         ▼          ▼               ▼
     MLflow    models/    FastAPI        Nextflow
   (params,   *.joblib   /predict      workflow.nf
   metrics,               /health      (exports, reports, logs)
    model)
                  │
                  ▼
        Docker image + GitHub Actions
        (CI tests + full pipeline run)
```

---

## Part 1 — Spatial Transcriptomics Analysis (R / Seurat)

The biological workflow processes Visium HD outputs (feature slice matrices, molecule information, barcode mappings, QC metrics, spatial metadata). Large raw files are excluded from the repository via `.gitignore`.

Three normalization strategies are implemented in parallel so their downstream effects can be compared: **standard LogNormalize**, **SCTransform (glmGamPoi)**, and **scran deconvolution**. Scripts for the SCTransform variant are suffixed `a`, and scran variants are suffixed `b`.

| Stage | Standard | SCTransform | scran |
|-------|----------|-------------|-------|
| Load data | `01_load_data.R` | shared | shared |
| QC metrics | `02_qc.R` | shared | shared |
| QC violin plots | `03_violin_plot.R` | shared | shared |
| Cell filtering | `04_filter_cells.R` | shared | shared |
| Normalization | `05_normalization.R` | `05a_sct.R` | `05b_scran.R` |
| PCA | `06_pca.R` | `06a_pcasct.R` | `06b_pcascran.R` |
| Clustering + UMAP | `07_clustering.R` | `07a_clusteringsct.R` | `07b_clusteringscran.R` |
| Marker genes | `08_markers.R` | `08a_markerssct.R` | `08b_markersscran.R` |
| SingleR annotation | `09_annotation.R` | `09a_annotationsct.R` | `09b_annotationscran.R` |
| Visualization | `10_visualization.R` | `10a_visualizationsct.R` | `10b_visualizationscran.R` |

Each full branch is runnable as a single command:

```bash
./run_standard.sh   # LogNormalize branch
./run_sct.sh        # SCTransform branch
./run_scran.sh      # scran deconvolution branch
```

Supporting scripts: `scripts/install_packages.R` installs the R dependencies, and `scripts/test_seurat.R` sanity-checks the Seurat installation.

Cluster-specific markers are called with the Wilcoxon rank sum test, and cell types are assigned automatically with **SingleR** against the Human Primary Cell Atlas reference. All figures and tables land in `results/`.

---

## Part 2 — Machine Learning Pipeline (Python)

The `pipeline/` package is an installable Python module (`pip install -e .`, configured in `pyproject.toml`) that turns tabular expression data into a trained classifier. Each stage is a separate, independently testable function.

| Module | Responsibility |
|--------|----------------|
| `pipeline/data_ingestion.py` | `load_dataset()` reads CSV or Parquet input and rejects unsupported formats |
| `pipeline/preprocessing.py` | `preprocess_features()` splits features from the `label` column and applies a `log1p` transform |
| `pipeline/feature_selection.py` | `select_features()` ranks features by mutual information and returns the top *n* indices |
| `pipeline/training.py` | `train_classifier()` fits a `StandardScaler` + linear `SVC` pipeline, with stratified splitting that degrades gracefully on tiny datasets |
| `pipeline/train_pipeline.py` | Orchestrates all four stages, logs to MLflow, and writes model artifacts |
| `pipeline/api.py` | FastAPI service that loads the trained artifacts and serves predictions |

Run the full training pipeline:

```bash
python -m pipeline.train_pipeline data/example.csv models
```

This writes `models/classifier.joblib` and `models/selected_features.joblib`. A small committed sample dataset lives at `data/example.csv` so the pipeline is runnable — and CI-verifiable — without the large raw data.

---

## Experiment Tracking with MLflow

`train_pipeline.py` wraps training in an MLflow run named `classifier_training` and records:

- **Parameters** — input path, feature count, selected feature indices
- **Metrics** — training accuracy
- **Model** — the fitted scikit-learn pipeline, logged via `mlflow.sklearn`

Recent MLflow versions put the plain filesystem store (`./mlruns`) into maintenance mode and raise an exception on use, so this project uses a **SQLite backend** instead:

```bash
export MLFLOW_TRACKING_URI=sqlite:///mlflow.db
python -m pipeline.train_pipeline data/example.csv models
mlflow ui --backend-store-uri sqlite:///mlflow.db
```

The same `sqlite:///mlflow.db` URI is set in the GitHub Actions pipeline workflow, so local and CI runs track experiments identically.

---

## Model Serving with FastAPI

`pipeline/api.py` exposes the trained model over HTTP:

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Liveness check, returns `{"status": "ok"}` |
| `/predict` | POST | Accepts `{"features": [[...]]}` and returns the predicted class label |

The service loads `models/classifier.joblib` and applies the persisted feature selection before predicting. If no trained artifact is present it falls back to a minimal in-memory model so the endpoint stays available.

```bash
uvicorn pipeline.api:app --host 0.0.0.0 --port 8000

curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{"features": [[1.0, 10.0]]}'
```

---

## Workflow Orchestration with Nextflow

`workflow.nf` chains the pipeline into a reproducible two-process DAG with published outputs:

- **`train_model`** — runs the training module, captures stdout/stderr to `train_model.log`, and emits `classifier.joblib`, `selected_features.joblib`, and `training_report.csv`
- **`summarize_results`** — consumes the model artifact, writes `summary_report.csv`, and republishes analysis figures and tables from `results/`

Outputs are routed to separate directories via `publishDir`: models to `exports/`, tables and figures to `reports/`, and logs to `logs/`.

```bash
nextflow run workflow.nf --input data/example.csv
```

---

## Containerization with Docker

The `Dockerfile` builds a slim Python 3.11 image that installs dependencies, copies the pipeline, tests, and Nextflow workflow, and defaults to serving the API on port 8000. `.dockerignore` keeps raw data, models, and other bulky artifacts out of the build context.

```bash
docker build -t visiumhd-pipeline .
docker run -p 8000:8000 visiumhd-pipeline
```

---

## Testing

`tests/test_pipeline.py` covers each pipeline stage in isolation using pytest, with `tmp_path` fixtures instead of committed data:

- CSV ingestion returns the expected shape and columns
- Preprocessing returns NumPy arrays with correct dimensions
- Feature selection returns the requested number of valid indices
- Training returns a fitted model exposing `predict`

```bash
PYTHONPATH=. pytest -q
```

---

## CI/CD with GitHub Actions

Two workflows run on every push to `main`/`master` and on every pull request.

**`.github/workflows/ci.yml` — CI**

Fast feedback loop: checkout, set up Python 3.11, install dependencies plus the local package in editable mode, and run the test suite.

**`.github/workflows/pipeline.yml` — SpatialPipeline**

Everything CI does, plus an end-to-end training run that asserts the sample dataset is present and then executes `pipeline.train_pipeline` against it with MLflow tracking enabled.

Two issues were fixed to get this workflow green:

1. **Missing training data in CI.** `data/` was fully gitignored, so `data/example.csv` never reached the runner. Tests still passed because they generate their own fixtures, which masked the problem until the training step. The ignore rule was narrowed to `data/*` with a `!data/example.csv` exception so the small sample dataset is version-controlled while real data stays out.
2. **MLflow filesystem store rejected.** The run failed on `mlflow.start_run()` because the `./mlruns` file store is in maintenance mode in current MLflow releases. The workflow now sets `MLFLOW_TRACKING_URI: sqlite:///mlflow.db`.

The training step is also guarded by an explicit `test -f data/example.csv`, so a missing dataset fails loudly at the right place instead of deep inside a stack trace.

---

## Quickstart

```bash
git clone https://github.com/swatipriyadarshini9/Spatial-Transcriptomics-MLOps.git
cd Spatial-Transcriptomics-MLOps

python -m pip install --upgrade pip
pip install -r requirements.txt
pip install -e .

PYTHONPATH=. pytest -q

export MLFLOW_TRACKING_URI=sqlite:///mlflow.db
python -m pipeline.train_pipeline data/example.csv models

uvicorn pipeline.api:app --reload
```

For the R analysis, install the R dependencies with `Rscript scripts/install_packages.R`, place Visium HD outputs under `raw_data/`, then run one of the `run_*.sh` scripts.

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── ci.yml                  # test-only workflow
│   └── pipeline.yml            # tests + end-to-end training run
├── data/
│   └── example.csv             # small committed sample dataset
├── pipeline/                   # installable Python ML package
│   ├── data_ingestion.py
│   ├── preprocessing.py
│   ├── feature_selection.py
│   ├── training.py
│   ├── train_pipeline.py
│   └── api.py
├── scripts/                    # R/Seurat analysis (01..10, a = SCT, b = scran)
├── tests/
│   └── test_pipeline.py
├── results/                    # UMAPs, violin plots, heatmaps, marker tables
├── run_standard.sh
├── run_sct.sh
├── run_scran.sh
├── workflow.nf                 # Nextflow orchestration
├── Dockerfile
├── .dockerignore
├── pyproject.toml
├── requirements.txt
├── mlflow.db                   # SQLite experiment tracking backend
└── .gitignore
```

Directories excluded from version control: `raw_data/`, `models/`, `mlruns/`, `logs/`, `seurat_objects/*.rds`, and large binary formats such as `.h5`, `.h5ad`, `.bam`, and `.mtx`.

---

## Reproducibility Notes

- Python dependencies are declared in `requirements.txt`; the pipeline itself is packaged via `pyproject.toml` so imports resolve the same way locally, in Docker, and in CI.
- The pipeline is pinned to Python 3.11 across the Dockerfile and both GitHub Actions workflows.
- Random seeds are fixed in feature selection (`random_state=42`) and training (`random_state=42`) so runs are deterministic.
- A committed sample dataset means every push exercises the full training path, not just unit tests.
- MLflow uses a SQLite backend, so experiment history is a single portable file rather than a sprawling directory tree.

---

## Results

Outputs in `results/`, produced for all three normalization branches:

| Artifact | Standard | SCTransform | scran |
|----------|----------|-------------|-------|
| UMAP clusters | `umap_clusters.png` | `umap_clusters_sct.png` | `umap_clusters_scran.png` |
| UMAP cell types | `umap_celltypes.png` | `umap_celltypes_sct.png` | `umap_celltypes_scran.png` |
| Count violin | `violin_nCountRNA.png` | `violin_nCountRNA_sct.png` | `violin_nCountRNA_scran.png` |
| Marker heatmap | `marker_heatmap.pdf` | `marker_heatmap_sct.pdf` | `marker_heatmap_scran.pdf` |
| Marker table | `markers.csv` | `markers_sct.csv` | `markers_scran.csv` |

Shared QC output: `qc_violin.png`.

---

## Technologies Used

**Bioinformatics** — Seurat, SCTransform, scran, SingleR, celldex, glmGamPoi

**Machine learning** — scikit-learn, NumPy, pandas, joblib

**MLOps** — MLflow, FastAPI, Uvicorn, Nextflow, Docker, GitHub Actions, pytest, Git

---

## Future Improvements

- Spatially variable gene analysis and cell-cell interaction modelling
- Graph neural networks for spatial domain detection
- Model registry and staged promotion in MLflow
- Automated model evaluation gates in CI before artifacts are published
- Interactive Streamlit dashboard over the served model
- Cloud deployment of the API with autoscaling

---

## Author

**Swati Priyadarshini**

MSc Bioinformatics — focused on spatial biology, computational genomics, AI/ML, and reproducible bioinformatics workflows.
