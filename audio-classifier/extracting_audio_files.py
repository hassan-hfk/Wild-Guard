import pandas as pd
import os
import shutil
from pathlib import Path

# Paths configuration — all relative to this script's directory
BASE_DIR = Path(__file__).resolve().parent
DATA_FILE = BASE_DIR / "esc50.csv"
AUDIO_SOURCE_DIR = BASE_DIR / "audio"

# Destination directories
DEST_DIRS = {
    "dog": BASE_DIR / "processed_wav_files" / "dog",
    "cat": BASE_DIR / "processed_wav_files" / "cat",
    "pig": BASE_DIR / "processed_wav_files" / "pig",
}

def main():
    # Create destination directories if they don't exist
    for dir_path in DEST_DIRS.values():
        dir_path.mkdir(parents=True, exist_ok=True)
        print(f"Created directory: {dir_path}")

    # Read CSV file
    try:
        df = pd.read_csv(DATA_FILE)
        print("Successfully read data file")
    except Exception as e:
        print(f"Error reading data file: {e}")
        return

    # Filter for target categories
    target_categories = ["dog", "cat", "pig"]
    filtered_df = df[df['category'].isin(target_categories)]
    print(f"Found {len(filtered_df)} files to organize")

    # Copy files to their respective directories
    copy_count = 0
    for _, row in filtered_df.iterrows():
        src_path = AUDIO_SOURCE_DIR / row['filename']
        dest_dir = DEST_DIRS[row['category']]
        dest_path = dest_dir / row['filename']

        try:
            if src_path.exists():
                shutil.copy2(src_path, dest_dir)
                copy_count += 1
                print(f"Copied: {row['filename']} to {dest_dir}")
            else:
                print(f"File not found: {src_path}")
        except Exception as e:
            print(f"Error copying {row['filename']}: {e}")

    print(f"\nOperation complete! Copied {copy_count} files.")

if __name__ == "__main__":
    main()
