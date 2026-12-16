<div align="center">
  <img src="basmala_project/Ruwad-Project-floraCareApp/flowra_care/assets/images/flora_care_logo.png" alt="FloraCare Logo" width="120" />
  <h1>FloraCare</h1>
  <p><strong>AI-Powered Plant Leaf Disease Detection &amp; Treatment Guidance System</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x%20%7C%20Dart%20%5E3.12.2-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/FastAPI-Backend-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI" />
    <img src="https://img.shields.io/badge/TensorFlow%20%2F%20Keras-EfficientNetB0-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white" alt="TensorFlow" />
    <img src="https://img.shields.io/badge/Supported%20Classes-15%20Classes%20(3%20Crops)-2E7D32?style=for-the-badge" alt="15 Classes" />
  </p>
</div>

---

## Project Overview

**FloraCare** is a cross-platform mobile and web application paired with a deep learning inference API for automated plant leaf disease diagnosis. Designed to assist growers, students, and agricultural enthusiasts, FloraCare allows users to capture a leaf photograph using their device camera or upload an existing image from the gallery, run real-time classification through a **FastAPI** backend powered by **TensorFlow/Keras (EfficientNetB0)**, and receive structured diagnosis details along with actionable treatment and prevention guidance.

---

## Problem Statement

Plant diseases cause substantial crop yield and quality losses when infections go undetected or are misidentified in early stages. Small-scale growers and home gardeners often lack immediate access to plant pathology specialists, while manual visual inspection is time-consuming and error-prone. There is a need for an accessible, fast, and easy-to-use tool that bridges computer vision disease classification with clear, practical horticultural care instructions.

---

## Project Objectives

- **Rapid Leaf Disease Screening:** Enable users to scan or upload a leaf image and receive a disease prediction with a confidence score within seconds.
- **Accessible Cross-Platform Interface:** Provide an intuitive **Flutter** application supporting live camera capture, gallery image selection, and a built-in sample fallback mode when a physical camera is unavailable.
- **Reliable Inference Service:** Serve a **FastAPI** REST endpoint (`POST /predict`) that validates uploaded images, preprocesses them to `224x224` RGB tensors, and runs **EfficientNetB0** classification.
- **Actionable Care Guidance:** Pair model predictions with severity indicators and structured treatment, plant care, prevention, safe-handling, and specialist-consultation recommendations.

---

## Application Preview

> [!NOTE]
> The screenshots below were captured during UI development under the earlier working title (*PlantCare AI*) prior to the final rebrand to **FloraCare** (`Flora Care` in the current source code).

<div align="center">
  <table>
    <tr>
      <td align="center" width="33%">
        <img src="screenshots/1.%20Splash.png" alt="Splash Screen" width="200" /><br />
        <sub><b>1. Splash Screen</b><br />Animated brand intro (<code>SplashScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/2.%20Home.png" alt="Home Screen" width="200" /><br />
        <sub><b>2. Home Screen</b><br />Camera &amp; gallery entry hub (<code>HomeScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/3.%20Camera.png" alt="Camera Screen" width="200" /><br />
        <sub><b>3. Camera Capture</b><br />Live viewfinder &amp; sample fallback (<code>CameraScreen</code>)</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="33%">
        <img src="screenshots/4.%20Image%20Preview.png" alt="Image Preview Screen" width="200" /><br />
        <sub><b>4. Image Preview</b><br />Clarity check before analysis (<code>ImagePreviewScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/5.%20AI%20Analysis.png" alt="AI Analysis Screen" width="200" /><br />
        <sub><b>5. AI Analysis</b><br />Scanning animation &amp; progress (<code>AiAnalysisScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/6.%20Diagnosis%20Result.png" alt="Diagnosis Result (Diseased)" width="200" /><br />
        <sub><b>6a. Diseased Result</b><br />Disease, confidence &amp; severity (<code>DiagnosisResultScreen</code>)</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="33%">
        <img src="screenshots/6b.%20Healthy%20Result.png" alt="Diagnosis Result (Healthy)" width="200" /><br />
        <sub><b>6b. Healthy Result</b><br />Healthy leaf confirmation (<code>DiagnosisResultScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/6c.%20Low%20Confidence.png" alt="Diagnosis Result (Low Confidence)" width="200" /><br />
        <sub><b>6c. Low Confidence</b><br />Photo quality tips &amp; retake (<code>DiagnosisResultScreen</code>)</sub>
      </td>
      <td align="center" width="33%">
        <img src="screenshots/7.%20Treatment%20and%20Prevention.png" alt="Treatment and Prevention Screen" width="200" /><br />
        <sub><b>7. Treatment &amp; Prevention</b><br />Care, prevention &amp; safety guide (<code>TreatmentScreen</code>)</sub>
      </td>
    </tr>
  </table>
</div>

---

## Key Features

- **Dual Image Acquisition:** Capture live leaf photos via the `camera` plugin (`ResolutionPreset.high`) or pick existing images from the device gallery via `image_picker` (resized up to `1600x1600` at 90% quality).
- **Camera Fallback Mode:** When running on devices or environments without an available camera (such as desktop browsers or emulators), `CameraScreen` provides built-in sample leaf types (`Early Blight`, `Healthy Leaf`, `Blurry Leaf`) for end-to-end UI testing.
- **Image Quality Confirmation:** Dedicated `ImagePreviewScreen` lets users verify sharpness and lighting before sending the image for inference.
- **Real-Time AI Scanning & Cancellation:** `AiAnalysisScreen` displays an animated scan bar and progress updates while communicating asynchronously with the FastAPI backend (30-second request timeout, with user cancellation support).
- **Structured Diagnosis Output:** Displays `DiagnosisStatus` (`healthy`, `diseased`, or `lowConfidence`), plant name, disease name, model confidence percentage, and `DiseaseSeverity` (`mild`, `moderate`, `severe`).
- **Horticultural Treatment Guides:** `DiseaseDatabase` provides detailed treatment plans (e.g., for *Tomato Early Blight* and *Tomato Late Blight*) covering treatment suggestions, plant care, prevention tips, safe handling, and specialist consultation criteria, while dynamically formatting all 15 PlantVillage-style backend labels.
- **RESTful Inference API:** FastAPI service with CORS enabled, image validation (`PIL.Image`), `GET /` health check, and `POST /predict` multipart file upload endpoint.

---

## Supported Plant Species

Based on `CLASS_NAMES` defined in [`back/main.py`](back/main.py), the active backend model classifies **15 classes** across **3 plant species**:

| Plant Species | Supported Classes (Exact Model Labels) | Class Count |
| :--- | :--- | :---: |
| **Bell Pepper** | `Pepper,_bell___Bacterial_spot`, `Pepper,_bell___healthy` | 2 |
| **Potato** | `Potato___Early_blight`, `Potato___Late_blight`, `Potato___healthy` | 3 |
| **Tomato** | `Tomato___Bacterial_spot`, `Tomato___Early_blight`, `Tomato___Late_blight`, `Tomato___Leaf_Mold`, `Tomato___Septoria_leaf_spot`, `Tomato___Spider_mites Two-spotted_spider_mite`, `Tomato___Target_Spot`, `Tomato___Tomato_Yellow_Leaf_Curl_Virus`, `Tomato___Tomato_mosaic_virus`, `Tomato___healthy` | 10 |

> [!IMPORTANT]
> The active inference pipeline in `back/main.py` is configured for these **15 classes** across **Bell Pepper, Potato, and Tomato**. Images of other plant species are outside the model's trained label space and will be mapped to the closest matching class or handled as low-confidence if the backend is unreachable.

---

## System Architecture

FloraCare follows a client-server architecture separating the Flutter mobile/web client from the Python TensorFlow inference server:

```mermaid
flowchart LR
    subgraph Client["Flutter Application (flowra_care)"]
        UI["Screens<br/>(Home / Camera / Preview)"]
        Service["PlantDiagnosisService<br/>(HTTP Multipart POST)"]
        Mapper["Diagnosis Mapper &amp;<br/>DiseaseDatabase"]
        ResultUI["DiagnosisResultScreen &amp;<br/>TreatmentScreen"]
    end

    subgraph Backend["FastAPI Server (back/main.py)"]
        API["POST /predict<br/>GET /"]
        Preprocess["Pillow Preprocessing<br/>(RGB, 224x224 Bilinear)"]
        Model["Keras EfficientNetB0<br/>(model.weights.h5, 15 classes)"]
    end

    UI -->|"LeafImageInput (bytes)"| Service
    Service -->|"POST /predict (multipart/form-data)"| API
    API --> Preprocess
    Preprocess -->|"Tensor (1, 224, 224, 3)"| Model
    Model -->|"Softmax Probabilities"| API
    API -->|"JSON: class_index, prediction, confidence"| Service
    Service --> Mapper
    Mapper -->|"PlantDiagnosis + TreatmentGuide"| ResultUI
```

---

## Technology Stack

| Layer | Technology | Details |
| :--- | :--- | :--- |
| **Frontend Framework** | Flutter &amp; Dart (`^3.12.2`) | Material UI (`AppTheme.lightTheme`), cross-platform mobile &amp; web |
| **Camera &amp; Media** | `camera: ^0.12.2`, `image_picker: ^1.2.4` | Live rear-camera capture and gallery image selection |
| **Networking (Client)** | `http: ^1.2.2` | Multipart file upload (`http.MultipartRequest`) to FastAPI |
| **Backend Framework** | FastAPI + Uvicorn | Async REST API (`GET /`, `POST /predict`) with CORS middleware |
| **AI / Deep Learning** | TensorFlow / Keras (`EfficientNetB0`) | `224x224x3` input, `GlobalAveragePooling2D`, `Dropout(0.3)`, `Dense(15, softmax)` |
| **Image Processing** | Pillow (`PIL`) &amp; NumPy | Image decoding, validation, RGB conversion, and bilinear resizing |

> [!NOTE]
> The `back/` directory also contains `config.json` and `metadata.json` (saved under Keras `3.15.1`) referencing a `MobileNetV2` (`128x128`) architecture, whereas `back/main.py` actively loads `model.weights.h5` with the `224x224` `EfficientNetB0` 15-class pipeline.

---

## Project Structure

```text
Ruwad-Project/
├── back/                                   # FastAPI backend & AI model artifacts
│   ├── config.json                         # Keras model configuration metadata
│   ├── main.py                             # FastAPI app, EfficientNetB0 loader & /predict endpoint
│   ├── metadata.json                         # Keras version & export timestamp
│   ├── model.weights.h5                    # Trained model weights
│   └── README.md                           # Backend quick-start notes (Arabic)
├── basmala_project/
│   ├── Ruwad-Project-floraCareApp/
│   │   ├── flowra_care/                    # Flutter application root
│   │   │   ├── assets/
│   │   │   │   └── images/
│   │   │   │       └── flora_care_logo.png # Application logo
│   │   │   ├── lib/
│   │   │   │   ├── data/
│   │   │   │   │   └── disease_database.dart       # Curated diagnosis & treatment guides
│   │   │   │   ├── models/
│   │   │   │   │   └── diagnosis_result.dart       # Data models (PlantDiagnosis, TreatmentGuide)
│   │   │   │   ├── screens/
│   │   │   │   │   ├── ai_analysis_screen.dart     # Scanning animation & API call
│   │   │   │   │   ├── camera_screen.dart          # Live camera & sample fallback
│   │   │   │   │   ├── diagnosis_result_screen.dart# Diagnosis summary & actions
│   │   │   │   │   ├── home_screen.dart            # Home entry screen
│   │   │   │   │   ├── image_preview_screen.dart   # Pre-analysis photo check
│   │   │   │   │   ├── splash_screen.dart          # Animated splash screen
│   │   │   │   │   └── treatment_screen.dart       # Treatment & prevention guide UI
│   │   │   │   ├── services/
│   │   │   │   │   └── plant_diagnosis_service.dart# Backend HTTP integration & label mapping
│   │   │   │   ├── theme/
│   │   │   │   │   └── app_theme.dart              # AppColors & Material theme
│   │   │   │   ├── widgets/
│   │   │   │   │   └── leaf_illustrations.dart     # Custom leaf cards & image views
│   │   │   │   ├── main.dart                       # App entry point (PlantCareApp)
│   │   │   │   └── prediction_service.dart         # Standalone prediction helper
│   │   │   ├── test/                               # Flutter test directory
│   │   │   └── pubspec.yaml                        # Flutter dependencies & asset declarations
│   │   └── README.md
│   └── WhatsApp Image *.jpeg               # Sample leaf test images
├── screenshots/                            # Mobile application UI screenshots (9 screens)
├── .gitignore
└── README.md
```

---

## Installation and Setup

### Prerequisites

- **Python 3.9+** with `pip`
- **Flutter SDK** (supporting Dart `^3.12.2`)
- A browser (e.g., Chrome) or mobile emulator/device for running the Flutter app

### 1. Backend Setup (FastAPI)

Navigate to the `back/` directory so `model.weights.h5` is resolved from the current working directory:

```bash
cd back
```

Create and activate a virtual environment (recommended), then install the required Python packages imported by `main.py`:

```bash
python -m venv .venv
# Windows (PowerShell):
.venv\Scripts\Activate.ps1
# macOS / Linux:
source .venv/bin/activate

pip install fastapi uvicorn python-multipart numpy pillow tensorflow
```

Start the FastAPI server on port `8000`:

- **Local development (same machine / Chrome):**
  ```bash
  uvicorn main:app --reload
  ```
- **Physical mobile device (on the same Wi-Fi network):**
  ```bash
  uvicorn main:app --host 0.0.0.0 --port 8000 --reload
  ```

Verify the server is running by visiting `http://127.0.0.1:8000` (expected response: `{"status": "ok", "classes": 15}`).

### 2. Frontend Setup (Flutter)

Open a second terminal and navigate to the Flutter project directory:

```bash
cd basmala_project/Ruwad-Project-floraCareApp/flowra_care
```

Install Dart/Flutter dependencies:

```bash
flutter pub get
```

Run the application:

- **On Chrome (Web):**
  ```bash
  flutter run -d chrome
  ```
- **On a connected Android/iOS device or emulator:**
  ```bash
  flutter run
  ```

> [!TIP]
> `PlantDiagnosisService` defaults to `http://127.0.0.1:8000/predict`. If testing from a physical phone or Android emulator, update `_predictUrl` in `lib/services/plant_diagnosis_service.dart` to your machine's local IPv4 address (e.g., `http://192.168.1.15:8000/predict`) or `http://10.0.2.2:8000/predict` for the Android emulator.

---

## How It Works

1. **Image Capture or Selection:** From `HomeScreen`, the user chooses **Scan with Camera** (`CameraScreen`) or **Upload from Gallery** (`image_picker`).
2. **Pre-Analysis Verification:** The selected image is passed as `LeafImageInput` to `ImagePreviewScreen`, where the user confirms the leaf is sharp and well-lit before tapping **Analyze Plant**.
3. **API Request:** `AiAnalysisScreen` invokes `PlantDiagnosisService.analyzeImage()`, which sends the raw image bytes as a `multipart/form-data` `POST` request under the `file` field to `http://127.0.0.1:8000/predict`.
4. **Server-Side Inference:**
   - `back/main.py` validates that the uploaded file is non-empty and decodable by Pillow.
   - `prepare_image()` converts the image to `RGB`, resizes it to `(224, 224)` with bilinear resampling, and expands it to a `(1, 224, 224, 3)` batch array.
   - The `EfficientNetB0` model outputs softmax probabilities across the 15 classes; the top class index, label, and rounded confidence percentage are returned as JSON.
5. **Diagnosis & Treatment Mapping:** The Flutter app maps the returned `prediction` string and `confidence` value into a `PlantDiagnosis` object—enriching known classes with curated `DiseaseDatabase` entries and rendering the final result in `DiagnosisResultScreen` with optional navigation to `TreatmentScreen`.

---

## API Reference

| Method | Endpoint | Request | Response (`200 OK`) |
| :--- | :--- | :--- | :--- |
| `GET` | `/` | None | `{"status": "ok", "classes": 15}` |
| `POST` | `/predict` | `multipart/form-data` (`file`: image file) | `{"class_index": int, "prediction": str, "confidence": float}` |

---

## Future Improvements

- **Expand Crop & Disease Coverage:** Train and deploy models covering additional crops (such as Apple, Corn/Maize, and Grape) and connect them to curated `DiseaseDatabase` treatment guides.
- **Configurable Backend URL:** Move the hardcoded `http://127.0.0.1:8000/predict` endpoint into an environment configuration or in-app settings screen for seamless switching between local and cloud deployments.
- **Offline On-Device Inference:** Export the trained model to TensorFlow Lite (`.tflite`) so leaf diagnosis can run directly on mobile devices without requiring an active backend server.
- **Scan History & Tracking:** Persist past diagnoses locally so growers can monitor plant recovery over time.
- **Confidence Thresholding & Out-of-Scope Rejection:** Add server-side or client-side confidence thresholds to explicitly flag non-leaf images or unsupported plant species.

---

## Team Members and Contributions

| Member | Role &amp; Contributions |
| :--- | :--- |
| **Basmala Mohamed** | Flutter mobile/web application UI &amp; UX (`flowra_care`), screens, theme, leaf illustrations, and `DiseaseDatabase` |
| **Menna Allah Ahmed** | FastAPI backend (`back/main.py`), AI model integration, and Flutter-to-FastAPI service integration (`PlantDiagnosisService`) |
| **Tasneem Abdulrahman** | Team Member |
| **Sarah Hassan** | Team Member |
| **Basma Hassan** | Team Member |
| **Heba Allah Mohamed** | Team Member |

---

## Acknowledgments

- **PlantVillage** dataset taxonomy for the 15 bell pepper, potato, and tomato disease/healthy class labels.
- **TensorFlow / Keras** for the `EfficientNetB0` architecture and deep learning tooling.
- **FastAPI** and **Flutter** open-source communities for enabling rapid cross-platform development and deployment.
- **UC IPM Plant Pathology**, **Cornell Vegetable MD**, and **PSU Extension Fruit Guide** referenced in the in-app horticultural treatment guides.
