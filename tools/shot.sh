#!/bin/bash
# Usage: tools/shot.sh <script.gd> [out.png] [WxH] [extra godot args...]  -- runs a SceneTree script under software Vulkan
S=$1; OUT=${2:-/tmp/shot.png}; RES=${3:-540x960}; shift 3 2>/dev/null
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json LP_NUM_THREADS=4
W=${RES%x*}; H=${RES#*x}
timeout 300 xvfb-run -a -s "-screen 0 ${W}x${H}x24" /opt/gd/godot --path /home/user/Marbleworks --rendering-driver vulkan --rendering-method mobile --resolution $RES --script $S -- $OUT "$@" 2>&1 | grep -v -E "^ALSA|^\s+at:|audio driver|dummy driver|^$"
