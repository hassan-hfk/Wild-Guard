# WildGuard — AI Wildlife Detection System

> Camera and microphone on a Raspberry Pi 5 that warn your phone when wildlife comes near.

A full-stack wildlife and intrusion detection system built for pond/farm safety. Combines real-time **visual detection** (YOLO on Raspberry Pi camera), **audio classification** (YAMNet), **Firebase backend**, and a **Flutter mobile app** for remote alerts and control.

<p align="center">
  <img src="docs/screenshots/home.jpg" width="260" alt="WildGuard home screen"/>
  &nbsp;
  <img src="docs/screenshots/alert.jpg" width="260" alt="Wildlife alert pushed to the phone"/>
  &nbsp;
  <img src="docs/screenshots/animal-profiles.jpg" width="260" alt="Animal profiles with safety precautions"/>
  <br/><i>Flutter app: home, a live wildlife alert from the Pi, and animal safety profiles</i>
</p>

**Contents:** [At a glance](#at-a-glance) · [Technical overview](#technical-overview) · [In depth](#in-depth) · [Getting started](#getting-started)

---

## At a glance

**What it is.** An edge AI system for farm and pond safety. A Raspberry Pi 5 watches with a camera (YOLO) and listens with a microphone (YAMNet audio classifier), writes detections to Firebase, and a Flutter app pushes alerts and safety information to the user's phone.

**Why it matters.** Wild animals near farms and homes are a real safety risk in rural areas. Combining sight and sound catches animals that a camera alone would miss at night or behind cover.

**Highlights**

- Custom YOLOv8 detector exported to NCNN for real-time use on the Pi
- YAMNet embeddings plus a small Keras classifier for animal sounds
- Flutter app with live alerts, detection history, remote arm/disarm and animal safety profiles
- Firebase Auth, Firestore and Cloud Messaging tie the pieces together

**Stack:** Python, YOLOv8 (NCNN), TensorFlow / YAMNet, Firebase, Flutter, Raspberry Pi 5

---

## Technical overview

### System Architecture

```
┌─────────────────────────────────┐        ┌──────────────────────┐
│     Raspberry Pi 5 (Edge)       │        │   Flutter Mobile App │
│                                 │        │                      │
│  ┌─────────────┐  ┌──────────┐  │        │  - Live alerts       │
│  │ YOLO Camera │  │ YAMNet   │  │◄──────►│  - Detection history │
│  │ Detection   │  │ Audio    │  │Firebase│  - Arm/disarm        │
│  └─────────────┘  └──────────┘  │        │  - Auth (email/      │
│           │             │       │        │    Google)           │
│           └──────┬──────┘       │        └──────────────────────┘
│                  ▼              │
│           Firebase Firestore    │
│           (detections +         │
│            commands)            │
└─────────────────────────────────┘
```

### Components

#### 1. RPi Backend (`rpi-backend/`)
Runs on Raspberry Pi 5. Listens for trigger commands from Firebase, then performs:
- **Camera detection** — YOLO (NCNN format) via Picamera2, detects animals/persons
- **Audio classification** — YAMNet embeddings → custom Keras classifier, detects animal sounds

#### 2. YAMNet Audio Classifier (`audio-classifier/`)
Training pipeline for the animal sound classification model:
- Extracts YAMNet embeddings from ESC-50 dataset audio
- Trains a lightweight Dense classifier on top
- Exports `.keras` model + label encoder for deployment on RPi

#### 3. Flutter App (`flutter-app/`, web build in `flutter-app-web/`)
Cross-platform mobile/web app (Android, iOS, Web):
- Firebase Auth (email/password + Google Sign-In)
- Real-time detection alerts via Firebase Cloud Messaging
- Detection history from Firestore
- Remote trigger control (camera / voice mode)

### Repository Layout

| Folder | What is in it |
|--------|---------------|
| `rpi-backend/` | Edge service for the Raspberry Pi 5: camera + microphone detection, Firebase sync |
| `audio-classifier/` | YAMNet embedding extraction, classifier training and live test scripts |
| `flutter-app/` | Mobile app (Android / iOS) |
| `flutter-app-web/` | Web build of the app |
| `scripts/` | Dataset download helper |
| `docs/screenshots/` | App screenshots |

---

## In depth

### Hardware (RPi Backend)

- Raspberry Pi 5 (8GB recommended)
- Raspberry Pi Camera Module 3
- USB microphone or I2S microphone
- Stable internet connection for Firebase

### Models

| Model | Purpose | Format |
|-------|---------|--------|
| YOLOv8 (custom trained) | Visual animal/person detection | NCNN (RPi optimized) |
| YAMNet + Dense classifier | Animal sound classification | Keras `.keras` |

Model weights are not included in this repo (too large). Train your own using the scripts in `audio-classifier/` or contact for pre-trained weights.

---

## Getting started

### Setup

#### RPi Backend

```bash
cd rpi-backend
pip install -r requirements.txt
```

Set up Firebase credentials:
```bash
# Download your service account key from:
# Firebase Console → Project Settings → Service Accounts → Generate new private key
# Save as firebase_credentials.json (never commit this file)
export FIREBASE_CREDENTIALS=firebase_credentials.json
export YOLO_MODEL_PATH=models/best_ncnn_model
export CLASSIFIER_PATH=models/final_animal_classifier.keras
export ENCODER_PATH=models/label_encoder_classes.npy

python main.py
```

#### Detector Training Data

```bash
export ROBOFLOW_API_KEY=your_key
python scripts/download_datasets.py
```

#### Audio Classifier Training

```bash
cd audio-classifier
pip install -r requirements.txt

# 1. Download ESC-50 dataset: https://github.com/karolpiczak/ESC-50
# 2. Place audio files in audio/ and esc50.csv in this directory
# 3. Extract and organize audio files
python extracting_audio_files.py

# 4. Train the YAMNet-based classifier
python YAMnet_embeddings.py

# 5. Test real-time classification
python test_voice_classification.py
```

#### Flutter App

```bash
cd flutter-app
flutter pub get
```

Configure Firebase:
1. Create a Firebase project at https://console.firebase.google.com
2. Add Android/iOS/Web apps to your project
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Update the web config in `lib/main.dart` with your project credentials
5. Run:
```bash
flutter run
```

---

## License

MIT — free to use, modify, and distribute.
