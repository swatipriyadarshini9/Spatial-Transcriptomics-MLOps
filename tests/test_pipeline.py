import numpy as np
import pandas as pd

from pipeline.data_ingestion import load_dataset
from pipeline.preprocessing import preprocess_features
from pipeline.feature_selection import select_features
from pipeline.training import train_classifier


def test_load_dataset_reads_csv(tmp_path):
    csv_path = tmp_path / "samples.csv"
    pd.DataFrame(
        {
            "gene_a": [1.0, 2.0, 3.0, 4.0],
            "gene_b": [4.0, 3.0, 2.0, 1.0],
            "label": ["control", "control", "case", "case"],
        }
    ).to_csv(csv_path, index=False)

    data = load_dataset(csv_path)

    assert data.shape[0] == 4
    assert set(data.columns) >= {"gene_a", "gene_b", "label"}


def test_preprocess_features_returns_numpy_arrays():
    data = pd.DataFrame(
        {
            "gene_a": [1.0, 2.0, 3.0, 4.0],
            "gene_b": [10.0, 20.0, 30.0, 40.0],
            "label": ["control", "control", "case", "case"],
        }
    )

    X, y = preprocess_features(data, target_column="label")

    assert isinstance(X, np.ndarray)
    assert isinstance(y, np.ndarray)
    assert X.shape == (4, 2)
    assert y.shape == (4,)


def test_select_features_returns_expected_count():
    X = np.array([[1.0, 2.0], [2.0, 1.0], [3.0, 0.5], [4.0, 0.2]])
    y = np.array([0, 0, 1, 1])

    selected = select_features(X, y, top_n=1)

    assert len(selected) == 1
    assert selected[0] in {0, 1}


def test_train_classifier_returns_trained_model():
    X = np.array([[0.0, 0.0], [1.0, 1.0], [2.0, 2.0], [3.0, 3.0]])
    y = np.array([0, 0, 1, 1])

    model = train_classifier(X, y)

    assert model is not None
    assert hasattr(model, "predict")
