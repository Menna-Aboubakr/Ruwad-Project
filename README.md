# FloraCare — Plant Disease Detection & Integration (`menna-backend-integration`)

This branch contains the integrated **FastAPI** backend and **Flutter** frontend for the **FloraCare** smart agriculture system.

## Supported Crops Scope (6 Plants Only)

The current model and detection pipeline are configured exclusively for **6 plant species**:

1. **Tomato (طماطم)**
2. **Pepper (فلفل)**
3. **Potato (بطاطس)**
4. **Corn / Maize (ذرة)**
5. **Grape (عنب)**
6. **Apple (تفاح)**

> **Out-of-Scope Notice:** Any input image or plant species outside these **6 supported plants** (**Tomato, Pepper, Potato, Corn, Grape, Apple**) is outside the current model's supported scope and must be reported/handled as **outside the 6 supported plants** rather than forced into a supported crop diagnosis.

## Repository Structure

- `back/` — FastAPI server, model weights (`model.weights.h5`), configuration, and metadata.
- `basmala_project/` — Flutter application (`Ruwad-Project-floraCareApp/flowra_care`) and sample leaf images.
- `.gitignore` — Excludes local cache, build artifacts, and environment files.

## Local Setup & Run

### 1. Backend (FastAPI — Port `8000`)
Run the backend server from the `back` directory so `model.weights.h5` loads cleanly on port `8000`.

### 2. Frontend (Flutter — Chrome)
Run the Flutter project (`basmala_project/Ruwad-Project-floraCareApp/flowra_care`) targeting Chrome and pointing to the FastAPI backend on port `8000`.

# Ruwad-Project