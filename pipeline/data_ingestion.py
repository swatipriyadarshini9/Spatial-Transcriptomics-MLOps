from pathlib import Path

import pandas as pd


def load_dataset(path):
    """Load a tabular dataset from CSV or parquet input."""
    file_path = Path(path)
    if file_path.suffix == ".csv":
        return pd.read_csv(file_path)
    if file_path.suffix == ".parquet":
        return pd.read_parquet(file_path)
    raise ValueError(f"Unsupported file format: {file_path.suffix}")
