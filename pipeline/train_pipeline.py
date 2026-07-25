import argparse
from pathlib import Path

import joblib
import mlflow

from pipeline.data_ingestion import load_dataset
from pipeline.feature_selection import select_features
from pipeline.preprocessing import preprocess_features
from pipeline.training import train_classifier


def main(input_path: str = "data/example.csv", output_dir: str = "models"):
    dataset = load_dataset(input_path)
    X, y = preprocess_features(dataset, target_column="label")
    selected = select_features(X, y, top_n=5)
    X_selected = X[:, selected] if selected else X

    output_dir_path = Path(output_dir)
    output_dir_path.mkdir(parents=True, exist_ok=True)

    with mlflow.start_run(run_name="classifier_training"):
        mlflow.log_param("input_path", input_path)
        mlflow.log_param("feature_count", X_selected.shape[1])
        mlflow.log_param("selected_features", selected)

        model = train_classifier(X_selected, y)
        accuracy = model.score(X_selected, y)
        mlflow.log_metric("accuracy", accuracy)
        mlflow.sklearn.log_model(model, "model")

    joblib.dump(model, output_dir_path / "classifier.joblib")
    joblib.dump(selected, output_dir_path / "selected_features.joblib")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Train a simple classifier pipeline")
    parser.add_argument("input_path", nargs="?", default="data/example.csv")
    parser.add_argument("output_dir", nargs="?", default="models")
    args = parser.parse_args()
    main(args.input_path, args.output_dir)
