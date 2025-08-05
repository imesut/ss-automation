#!/bin/bash

SOURCE_DIR="./swiper_out_ss"
TARGET_DIR="./swiper_out_organized"

mkdir -p "$TARGET_DIR"

for file in "$SOURCE_DIR"/*.jpg; do
  filename=$(basename "$file")

  # Match pattern: locale-FRAMEX-RES.jpg
  if [[ $filename =~ ^([^-]+)-([^-.]+)-([0-9]+x[0-9]+)\.jpg$ ]]; then
    locale="${BASH_REMATCH[1]}"
    frame="${BASH_REMATCH[2]}"
    resolution="${BASH_REMATCH[3]}"

    # Create destination directory
    dest_dir="$TARGET_DIR/$locale/$resolution"
    mkdir -p "$dest_dir"

    # Move and rename file
    cp "$file" "$dest_dir/$frame.jpg"
    echo "Moved $filename → $dest_dir/$frame.jpg"
  else
    echo "Skipped: $filename (unrecognized format)"
  fi
done
