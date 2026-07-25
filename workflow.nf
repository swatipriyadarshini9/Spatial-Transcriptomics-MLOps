#!/usr/bin/env nextflow

params.input = 'data/example.csv'
params.models_dir = 'models'
params.exports_dir = 'exports'
params.reports_dir = 'reports'
params.logs_dir = 'logs'

process train_model {
  publishDir params.exports_dir, mode: 'copy', overwrite: true, pattern: '*.joblib'
  publishDir params.reports_dir, mode: 'copy', overwrite: true, pattern: '*.csv'
  publishDir params.logs_dir, mode: 'copy', overwrite: true, pattern: '*.log'

  input:
    path input_csv

  output:
    path 'classifier.joblib'
    path 'selected_features.joblib'
    path 'training_report.csv'
    path 'train_model.log'

  script:
    """
    mkdir -p ${params.models_dir}

    {
      echo "Starting training"
      python -m pipeline.train_pipeline $input_csv ${params.models_dir}
      echo "Training complete"
      python - <<'PY'
from pathlib import Path
Path('training_report.csv').write_text('step,status\\ntrain,done\\n', encoding='utf-8')
PY
    } > train_model.log 2>&1
    """
}

process summarize_results {
  publishDir params.reports_dir, mode: 'copy', overwrite: true, pattern: '*.{csv,png,pdf,html}'
  publishDir params.logs_dir, mode: 'copy', overwrite: true, pattern: '*.log'

  input:
    path model_artifact

  output:
    path 'summary_report.csv'
    path 'summary.log'
    path '*.png', optional: true
    path '*.pdf', optional: true
    path '*.html', optional: true

  script:
    """
    python - <<'PY'
from pathlib import Path
import shutil

Path('summary_report.csv').write_text('dataset,artifact,status\\n${params.input},${model_artifact},published\\n', encoding='utf-8')
Path('summary.log').write_text('summary process completed\\n', encoding='utf-8')

source_dir = Path('${projectDir}/results')
if source_dir.exists():
    for item in source_dir.iterdir():
        if item.is_file() and item.suffix.lower() in {'.csv', '.png', '.pdf', '.html'}:
            shutil.copy2(item, Path.cwd() / item.name)
PY
    """
}

workflow {
  train_model_ch = train_model(file(params.input))
  summarize_results(train_model_ch[0])
}
