#!/bin/bash
# Usage: tools/ui_shots.sh [out_dir]   -> PNGs at 1080x1920, 1080x2400, 1536x2048 (software Vulkan)
OUT=${1:-/tmp/ui_shots}
PROJ=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$OUT"
for R in 1080x1920 1080x2400 1536x2048; do
  VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1536x2400x24" \
    /opt/gd/godot --path "$PROJ" --rendering-driver vulkan --resolution $R res://tests/ui_shots.tscn -- --shots "$OUT" "${@:2}"
done
