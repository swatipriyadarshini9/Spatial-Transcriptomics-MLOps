from pathlib import Path

import joblib
import numpy as np
from fastapi import FastAPI
from pydantic import BaseModel

from pipeline.training import train_classifier

app = FastAPI(title="VisiumHD classifier API")

MODEL_PATH = Path(__file__).resolve().parents[1] / "models" / "classifier.joblib"
SELECTED_FEATURES_PATH = Path(__file__).resolve().parents[1] / "models" / "selected_features.joblib"


class PredictionRequest(BaseModel):
    features: list[list[float]]


class PredictionResponse(BaseModel):
    prediction: str


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/predict", response_model=PredictionResponse)
def predict(request: PredictionRequest) -> PredictionResponse:
    if MODEL_PATH.exists():
        model = joblib.load(MODEL_PATH)
        selected = joblib.load(SELECTED_FEATURES_PATH) if SELECTED_FEATURES_PATH.exists() else []
    else:
        model = train_classifier([[0.0, 0.0], [1.0, 1.0], [2.0, 2.0], [3.0, 3.0]], [0, 0, 1, 1])
        selected = []

    features_array = np.asarray(request.features, dtype=float)
    if selected:
        features_array = features_array[:, selected]
    prediction = model.predict(features_array)
    return PredictionResponse(prediction=str(prediction[0]))
