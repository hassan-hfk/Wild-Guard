import os
import numpy as np
import pandas as pd
import tensorflow as tf
import tensorflow_hub as hub
import librosa

from sklearn.preprocessing import LabelEncoder
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Dense, Dropout
from tensorflow.keras.utils import to_categorical
from tensorflow.keras.callbacks import EarlyStopping, ModelCheckpoint

# Load YAMNet model from TensorFlow Hub
yamnet_model_handle = 'https://tfhub.dev/google/yamnet/1'
yamnet_model = hub.load(yamnet_model_handle)

def extract_embeddings(wav_path):
    # Load and preprocess audio
    waveform, sr = librosa.load(wav_path, sr=16000, mono=True)
    waveform = waveform[:16000 * 30]  # Trim to 30 seconds
    scores, embeddings, spectrogram = yamnet_model(waveform)
    return embeddings.numpy()

# Prepare dataset
data = []
labels = []
root_dir = 'processed_wav_files'

for label in os.listdir(root_dir):
    class_dir = os.path.join(root_dir, label)
    if os.path.isdir(class_dir):
        for filename in os.listdir(class_dir):
            if filename.endswith('.wav'):
                file_path = os.path.join(class_dir, filename)
                try:
                    emb = extract_embeddings(file_path)
                    mean_emb = np.mean(emb, axis=0)  # Average over time axis
                    data.append(mean_emb)
                    labels.append(label)
                except Exception as e:
                    print(f"Failed on {file_path}: {e}")

# Convert to numpy arrays
X = np.array(data)
y = np.array(labels)

print(f"Extracted {X.shape[0]} averaged embeddings of shape {X.shape[1]}")

# Encode labels
encoder = LabelEncoder()
y_encoded = encoder.fit_transform(y)
y_categorical = to_categorical(y_encoded)

# Train-test split with stratification
X_train, X_test, y_train, y_test = train_test_split(
    X, y_categorical, test_size=0.2, random_state=42, stratify=y_encoded
)

# Build the classifier model
model = Sequential([
    tf.keras.Input(shape=(1024,)),
    Dense(512, activation='relu'),
    Dropout(0.3),
    Dense(256, activation='relu'),
    Dropout(0.3),
    Dense(y_categorical.shape[1], activation='softmax')
])

# Compile the model
model.compile(optimizer='adam', loss='categorical_crossentropy', metrics=['accuracy'])

# Add early stopping and checkpoint
early_stop = EarlyStopping(patience=10, restore_best_weights=True)
checkpoint = ModelCheckpoint("best_animal_classifier.keras", save_best_only=True)

# Train the model
history = model.fit(
    X_train, y_train,
    epochs=100,
    batch_size=64,
    validation_data=(X_test, y_test),
    callbacks=[early_stop, checkpoint]
)

# Evaluate the model
loss, acc = model.evaluate(X_test, y_test)
print(f"Test Accuracy: {acc:.2f}")

# Classification report
y_pred = model.predict(X_test)
y_pred_classes = np.argmax(y_pred, axis=1)
y_true_classes = np.argmax(y_test, axis=1)

print(classification_report(y_true_classes, y_pred_classes, target_names=encoder.classes_))

# Save final model and label encoder
model.save("final_animal_classifier.keras")
np.save("label_encoder_classes.npy", encoder.classes_)
