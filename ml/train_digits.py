"""Train the offline 28x28 digit classifier used by Flutter."""
import os
from pathlib import Path

os.environ.setdefault("TF_NUM_INTRAOP_THREADS", "2")
os.environ.setdefault("TF_NUM_INTEROP_THREADS", "2")
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")
import numpy as np
import tensorflow as tf

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "models" / "digits.tflite"
tf.keras.utils.set_random_seed(42)
rng = np.random.default_rng(42)


def synthetic_one_or_four(label):
    """Add common angular handwritten forms to the MNIST training set."""
    if label == 1:
        points = [(0, .48), (.65, 0), (.72, 1)]
        if rng.random() < .45:
            points = [(.12, .2), (.5, 0), (.5, 1)]
    else:
        points = [(.72, 0), (0, .67), (1, .67), (.72, .67), (.72, 1)]
    width = rng.uniform(.32, .67)
    height = rng.uniform(.85, 1)
    pts = np.array(points, dtype=float) * [width, height]
    pts += rng.normal(0, .018, pts.shape)
    yy, xx = np.mgrid[0:28, 0:28]
    pts *= 19 / height
    pts -= (pts.max(axis=0) + pts.min(axis=0)) / 2
    pts += [13.5 + rng.uniform(-1, 1), 13.5 + rng.uniform(-1, 1)]
    ink = np.zeros((28, 28))
    radius = rng.uniform(.8, 1.5)
    for a, b in zip(pts[:-1], pts[1:]):
        v = b - a
        t = np.clip(((xx-a[0])*v[0] + (yy-a[1])*v[1]) / (v @ v + 1e-8), 0, 1)
        dist = (xx-a[0]-t*v[0])**2 + (yy-a[1]-t*v[1])**2
        ink = np.maximum(ink, np.exp(-dist / (2 * radius**2)))
    return ink.astype("float32")


def main():
    (x, y), (xt, yt) = tf.keras.datasets.mnist.load_data()
    x = x.astype("float32") / 255
    xt = xt.astype("float32") / 255
    labels = rng.choice([1, 4], size=12000)
    synthetic = np.stack([synthetic_one_or_four(int(n)) for n in labels])
    x = np.concatenate([x, synthetic])
    y = np.concatenate([y, labels])
    model = tf.keras.Sequential([
        tf.keras.layers.Input((28, 28, 1)),
        tf.keras.layers.RandomRotation(.035),
        tf.keras.layers.RandomTranslation(.06, .06),
        tf.keras.layers.RandomZoom(.08),
        tf.keras.layers.Conv2D(24, 3, activation="relu"),
        tf.keras.layers.MaxPooling2D(),
        tf.keras.layers.Conv2D(48, 3, activation="relu"),
        tf.keras.layers.MaxPooling2D(),
        tf.keras.layers.Flatten(),
        tf.keras.layers.Dense(64, activation="relu"),
        tf.keras.layers.Dense(10, activation="softmax"),
    ])
    model.compile(optimizer="adam", loss="sparse_categorical_crossentropy", metrics=["accuracy"])
    model.fit(x[..., None], y, batch_size=128, epochs=8, validation_split=.1)
    print("MNIST test:", model.evaluate(xt[..., None], yt, verbose=0))
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(converter.convert())
    print("Saved", OUT)


if __name__ == "__main__":
    main()
