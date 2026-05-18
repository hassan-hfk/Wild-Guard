import sounddevice as sd
import numpy as np
import tensorflow as tf
import tensorflow_hub as hub
import queue
import time
from tensorflow.keras.models import load_model

# Load classifier and label encoder
model = load_model('animal_classifier.keras')
label_classes = np.load('label_encoder_classes.npy')

# Load YAMNet model
yamnet_model = hub.load('https://tfhub.dev/google/yamnet/1')

# Audio settings
SAMPLE_RATE = 16000
DURATION = 2  # seconds
BLOCK_SIZE = SAMPLE_RATE * DURATION

# Queue for audio
q = queue.Queue()

def audio_callback(indata, frames, time_info, status):
    if status:
        print("Status:", status)
    q.put(indata.copy())

def extract_embeddings(waveform):
    waveform = waveform.flatten()
    scores, embeddings, spectrogram = yamnet_model(waveform)
    return embeddings.numpy()

def predict_animal(embeddings):
    predictions = model.predict(embeddings)
    predicted_indices = np.argmax(predictions, axis=1)
    predicted_labels = label_classes[predicted_indices]
    values, counts = np.unique(predicted_labels, return_counts=True)
    if len(values) > 0:
        most_common = values[np.argmax(counts)]
        return most_common
    return None

def main():
    print("Starting real-time voice classification...")
    with sd.InputStream(channels=1, samplerate=SAMPLE_RATE, blocksize=BLOCK_SIZE, callback=audio_callback):
        while True:
            audio_block = q.get()
            try:
                embeddings = extract_embeddings(audio_block)
                result = predict_animal(embeddings)
                if result:
                    print(f"Detected animal sound: {result}")
            except Exception as e:
                print(f"Error processing audio block: {e}")
            time.sleep(0.1)

if __name__ == '__main__':
    main()
