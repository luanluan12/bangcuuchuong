"""Export the trained TFLite CNN weights for the portable Dart runtime."""
import os
from pathlib import Path
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")
import numpy as np
import tensorflow as tf

root = Path(__file__).resolve().parents[1] / "assets/models"
interpreter = tf.lite.Interpreter(model_path=str(root / "digits.tflite"),
                                  experimental_preserve_all_tensors=True)
interpreter.allocate_tensors()
details = interpreter.get_tensor_details()


def tensor(shape):
    matches = [d for d in details if tuple(d["shape"]) == shape]
    if len(matches) != 1:
        raise ValueError(f"Expected one tensor {shape}, found {len(matches)}")
    return interpreter.get_tensor(matches[0]["index"]).astype("<f4")


weights = [
    tensor((24, 3, 3, 1)), tensor((24,)),
    tensor((48, 3, 3, 24)), tensor((48,)),
    tensor((64, 1200)), tensor((64,)),
    tensor((10, 64)), tensor((10,)),
]
with (root / "digits.weights").open("wb") as f:
    for w in weights:
        f.write(w.tobytes(order="C"))
print("Exported", root / "digits.weights")
