import numpy as np
import pandas as pd


def preprocess_features(data: pd.DataFrame, target_column: str = "label"):
    """Prepare a feature matrix and target vector for classification."""
    features = [col for col in data.columns if col != target_column]
    X = data[features].to_numpy(dtype=float)
    y = data[target_column].astype(str).to_numpy()

    X = np.log1p(X)
    return X, y
