#!/bin/bash
# exif-checker.sh
# Show media metadata with exiftool + ffprobe
# Usage:
#   ./exif-checker.sh          -> prompt once at start
#   ./exif-checker.sh --all    -> always show full metadata
#   ./exif-checker.sh --basic  -> only show summary (no full exif/ffprobe)

set -e
shopt -s nullglob

files=(*.jpg *.jpeg *.png *.mp4 *.mov *.avi *.mkv *.webm)

if [ ${#files[@]} -eq 0 ]; then
  echo "No media files found in current directory."
  exit 1
fi

# Default mode = prompt
mode="prompt"

# Parse argument
case "$1" in
  --all) mode="all" ;;
  --basic) mode="basic" ;;
esac

# If prompt mode, ask once
if [ "$mode" == "prompt" ]; then
  read -p "Always show FULL exiftool + ffprobe output for ALL files? [y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] && mode="all" || mode="perfile"
fi

# Process files
for file in "${files[@]}"; do
  echo "============================================================"
  echo "FILE: $file"
  echo "============================================================"

  # Basic info
  mime=$(file --mime-type -b "$file")
  size=$(du -h "$file" | cut -f1)
  echo "MIME/Type       : $mime"
  echo "File size       : $size"

  # ffprobe summary (video streams only)
  ffprobe -v error -select_streams v:0 \
          -show_entries stream=codec_name,width,height,duration,bit_rate \
          -of default=noprint_wrappers=1 "$file" || true

  case "$mode" in
    all)
      echo "----- exiftool (grouped, raw) -----"
      exiftool -G -a -s "$file"
      echo "----- ffprobe (json) -----"
      ffprobe -v quiet -print_format json -show_format -show_streams "$file"
      ;;
    perfile)
      read -p "Show FULL exiftool + ffprobe output for this file? [y/N/q] " choice
      case "$choice" in
        [Yy]*)
          echo "----- exiftool (grouped, raw) -----"
          exiftool -G -a -s "$file"
          echo "----- ffprobe (json) -----"
          ffprobe -v quiet -print_format json -show_format -show_streams "$file"
          ;;
        [Qq]*) exit 0 ;;
      esac
      ;;
    basic)
      # nothing more
      ;;
  esac
done
