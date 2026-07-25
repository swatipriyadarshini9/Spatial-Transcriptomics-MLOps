import numpy as np
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC
from sklearn.model_selection import train_test_split


def train_classifier(X, y, test_size: float = 0.25, random_state: int = 42):
    """Train a simple SVM classifier with scaling."""
    X = np.asarray(X, dtype=float)
    y = np.asarray(y)

    if len(y) < 6 or np.unique(y).size < 2:
        X_train, y_train = X, y
    else:
        min_class_count = min(np.sum(y == label) for label in np.unique(y))
        if min_class_count < 2:
            X_train, y_train = X, y
        else:
            try:
                X_train, _, y_train, _ = train_test_split(
                    X,
                    y,
                    test_size=min(test_size, 0.5),
                    random_state=random_state,
                    stratify=y,
                )
            except ValueError:
                X_train, y_train = X, y

    model = Pipeline(
        steps=[
            ("scaler", StandardScaler()),
            ("svc", SVC(kernel="linear", C=1.0, random_state=random_state)),
        ]
    )
    model.fit(X_train, y_train)
    return model
