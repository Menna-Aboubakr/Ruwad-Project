import io
import numpy as np
from PIL import Image, UnidentifiedImageError
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.applications import EfficientNetB0

app = FastAPI(title="FloraCare Plant Disease API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

MODEL_PATH = "model.weights.h5"




IMG_SIZE = (224, 224)

CLASS_NAMES = [
    "Pepper,_bell___Bacterial_spot",
    "Pepper,_bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___healthy",
]


def load_plant_model(path: str):
    try:
        return tf.keras.models.load_model(path, compile=False)
    except Exception as exc:
        print(f"load_model fallback triggered: {exc}")
        base_model = EfficientNetB0(
            weights=None,
            include_top=False,
            input_shape=(224, 224, 3),
        )
        rebuilt = models.Sequential([
            base_model,
            layers.GlobalAveragePooling2D(),
            layers.Dropout(0.3),
            layers.Dense(15, activation="softmax"),
        ])
        rebuilt.load_weights(path, skip_mismatch=True)
        return rebuilt


model = load_plant_model(MODEL_PATH)


def prepare_image(image_bytes: bytes) -> np.ndarray:
    try:
        img = Image.open(io.BytesIO(image_bytes))
        img.load()
    except (UnidentifiedImageError, OSError) as exc:
        raise HTTPException(
            status_code=400,
            detail="الملف المرفوع ليس صورة صالحة أو تالف.",
        ) from exc

    img = img.convert("RGB")
    img = img.resize(IMG_SIZE, Image.Resampling.BILINEAR)
    arr = tf.keras.preprocessing.image.img_to_array(img)
    arr = np.expand_dims(arr, axis=0)
    return arr


@app.get("/")
async def root():
    return {"status": "ok", "classes": len(CLASS_NAMES)}


@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    image_bytes = await file.read()
    if not image_bytes:
        raise HTTPException(status_code=400, detail="الملف المرفوع فارغ.")

    processed = prepare_image(image_bytes)

    preds = model.predict(processed, verbose=0)
    probs = preds[0]
    idx = int(np.argmax(probs))
    confidence = float(probs[idx])

    label = CLASS_NAMES[idx] if idx < len(CLASS_NAMES) else f"class_{idx}"
    confidence_pct = round(confidence * 100, 2)

    print(f"Predicted: {label} ({confidence_pct}%) [idx={idx}]")

    return {
        "class_index": idx,
        "prediction": label,
        "confidence": confidence_pct,
    }