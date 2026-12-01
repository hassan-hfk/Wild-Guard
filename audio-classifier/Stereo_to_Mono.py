import os
import librosa
import soundfile as sf

def convert_if_needed(input_folder, output_folder):
    os.makedirs(output_folder, exist_ok=True)

    for root, _, files in os.walk(input_folder):
        for file in files:
            if file.endswith(".wav"):
                input_path = os.path.join(root, file)
                relative_path = os.path.relpath(input_path, input_folder)
                output_path = os.path.join(output_folder, relative_path)
                os.makedirs(os.path.dirname(output_path), exist_ok=True)

                try:
                    # Load original audio (don't force mono yet)
                    audio, sr = sf.read(input_path)
                    needs_conversion = False

                    # Check number of channels
                    if len(audio.shape) > 1 and audio.shape[1] > 1:
                        needs_conversion = True

                    # Check sample rate
                    if sr != 16000:
                        needs_conversion = True

                    if needs_conversion:
                        # Load in librosa with conversion to mono and resampling
                        audio, sr = librosa.load(input_path, sr=16000, mono=True)
                        sf.write(output_path, audio, samplerate=16000)
                        print(f"Converted: {input_path} -> {output_path}")
                    else:
                        # Copy as-is
                        sf.write(output_path, audio, samplerate=sr)
                        print(f"Copied (already OK): {input_path} -> {output_path}")

                except Exception as e:
                    print(f"Failed to process {input_path}: {e}")

# Example usage
names = ["Aslan","Bear","Cat","Monkey"]
for i in names:
    input_folder = f'{i}'
    output_folder = f'processed_{i}_files'
    convert_if_needed(input_folder, output_folder)
