"""Smoke-test the exported TFLite model on representative touch strokes."""
import os
from pathlib import Path
os.environ.setdefault("TF_NUM_INTRAOP_THREADS", "2")
os.environ.setdefault("TF_NUM_INTEROP_THREADS", "2")
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")
import numpy as np
import tensorflow as tf

model = Path(__file__).resolve().parents[1] / "assets/models/digits.tflite"
interpreter = tf.lite.Interpreter(model_path=str(model))
interpreter.allocate_tensors()


def raster(points):
    p = np.array(points, dtype=float)
    lo, hi = p.min(axis=0), p.max(axis=0)
    p = 13.5 + (p - (lo + hi) / 2) * (19 / max(hi - lo))
    y, x = np.mgrid[0:28, 0:28]
    d = np.full((28, 28), np.inf)
    for a, b in zip(p[:-1], p[1:]):
        v = b - a
        t = np.clip(((x-a[0])*v[0] + (y-a[1])*v[1]) / max(v @ v, 1e-8), 0, 1)
        d = np.minimum(d, (x-a[0]-t*v[0])**2 + (y-a[1]-t*v[1])**2)
    return np.exp(-d / (2 * 1.05**2)).astype("float32")[None, ..., None]


examples = {
    1: [(0, 95), (55, 0), (65, 130)],
    0: [(35, 0), (8, 13), (0, 60), (5, 100), (28, 115), (56, 101), (69, 60), (65, 20), (35, 0)],
    3: [(0, 10), (22, 0), (40, 8), (39, 25), (12, 41), (34, 43), (47, 59), (48, 80), (38, 91), (20, 90)],
}
for expected, points in examples.items():
    interpreter.set_tensor(interpreter.get_input_details()[0]["index"], raster(points))
    interpreter.invoke()
    scores = interpreter.get_tensor(interpreter.get_output_details()[0]["index"])[0]
    actual = int(np.argmax(scores))
    print(f"Expected {expected}, predicted {actual}, confidence {scores[actual]:.3f}")
    if actual != expected:
        raise SystemExit(1)
