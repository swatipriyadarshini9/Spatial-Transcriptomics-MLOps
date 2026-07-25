import numpy as np
from sklearn.feature_selection import mutual_info_classif


def select_features(X: np.ndarray, y: np.ndarray, top_n: int = 5):
    """Rank features using mutual information and return the top indices."""
    if X.shape[1] == 0:
        return []
    scores = mutual_info_classif(X, y, random_state=42)
    ranked = np.argsort(scores)[::-1]
    return ranked[: min(top_n, len(ranked))].tolist()
