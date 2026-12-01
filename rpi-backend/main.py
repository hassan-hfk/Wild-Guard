import os
import numpy as np
import tensorflow as tf
import tensorflow_hub as hub
import librosa
import sounddevice as sd
import datetime
import time
import cv2
import firebase_admin
from firebase_admin import credentials, firestore
from sklearn.preprocessing import LabelEncoder
from tensorflow.keras.models import load_model
from picamera2 import Picamera2
from libcamera import Transform
from ultralytics import YOLO
import RPi.GPIO as GPIO

# GPIO setup
GPIO.setmode(GPIO.BCM)

# Firebase setup
# Download your service account key from Firebase Console →
# Project Settings → Service Accounts → Generate new private key
# Save it as 'firebase_credentials.json' in this directory (never commit it)
FIREBASE_CREDENTIALS = os.environ.get(
    'FIREBASE_CREDENTIALS', 'firebase_credentials.json'
)
cred = credentials.Certificate(FIREBASE_CREDENTIALS)
firebase_admin.initialize_app(cred)
db = firestore.client()

# Load YOLO camera model
# Place your trained NCNN model in the models/ directory
YOLO_MODEL_PATH = os.environ.get('YOLO_MODEL_PATH', 'models/best_ncnn_model')
model = YOLO(YOLO_MODEL_PATH)

# Initialize camera
picam2 = Picamera2()
config = picam2.create_preview_configuration(main={"size": (3280, 2464)})
config["transform"] = Transform(vflip=1)
picam2.configure(config)
picam2.start()

# Load YAMNet model and classifier
yamnet_model = hub.load('https://tfhub.dev/google/yamnet/1')

CLASSIFIER_PATH = os.environ.get(
    'CLASSIFIER_PATH', 'models/final_animal_classifier.keras'
)
ENCODER_PATH = os.environ.get(
    'ENCODER_PATH', 'models/label_encoder_classes.npy'
)
classifier = load_model(CLASSIFIER_PATH)
encoder_classes = np.load(ENCODER_PATH, allow_pickle=True)
label_encoder = LabelEncoder()
label_encoder.classes_ = encoder_classes

# Voice classification settings
SAMPLERATE = 16000
DURATION = 5  # seconds

def extract_embeddings_from_audio(waveform):
    waveform = waveform[:16000 * 30]
    scores, embeddings, spectrogram = yamnet_model(waveform)
    emb = np.mean(embeddings.numpy(), axis=0)
    return emb

def perform_voice_classification():
    print("Listening for audio...")
    audio = sd.rec(
        int(SAMPLERATE * DURATION), samplerate=SAMPLERATE,
        channels=1, dtype='float32'
    )
    sd.wait()
    audio = audio.flatten()

    embeddings = extract_embeddings_from_audio(audio)
    prediction = classifier.predict(np.array([embeddings]))
    predicted_class = np.argmax(prediction, axis=1)
    animal_detected = label_encoder.inverse_transform(predicted_class)[0]

    timestamp = datetime.datetime.now().isoformat()
    detection_data = {'animal': animal_detected, 'timestamp': timestamp}
    db.collection('detections').add(detection_data)
    print(f"Voice Detection stored: {detection_data}")

def perform_detection():
    animal_detected = None
    main_img = picam2.capture_array()
    frame = cv2.resize(main_img, (640, 640))
    frame = cv2.cvtColor(frame, cv2.COLOR_RGB2BGR)

    results = model.track(source=frame, conf=0.75, show=True)

    for r in results:
        for i in r.boxes.cls:
            animal_detected = model.names[int(i)]
            print(f"Detected animal: {animal_detected}")

    if animal_detected:
        timestamp = datetime.datetime.now().isoformat()
        detection_data = {'animal': animal_detected, 'timestamp': timestamp}
        db.collection('detections').add(detection_data)
        print(f"Camera Detection stored: {detection_data}")
    else:
        print("No animal detected.")

def listen_for_trigger(doc_ref):
    last_trigger = None
    print("Listening for trigger changes...")

    while True:
        doc = doc_ref.get()
        if doc.exists:
            data = doc.to_dict()
            trigger_value = data.get('trigger', '')
            print(trigger_value)

            if last_trigger != trigger_value:
                print(f"New trigger: {trigger_value}")
                last_trigger = trigger_value

            if trigger_value == "camera":
                print("Camera detection triggered")
                for _ in range(4):
                    perform_detection()
            elif trigger_value == "voice":
                print("Voice classification triggered")
                perform_voice_classification()
            else:
                print("No valid trigger received.")

        time.sleep(2)

if __name__ == '__main__':
    mode_doc = db.collection('commands').document('mode')
    listen_for_trigger(mode_doc)
