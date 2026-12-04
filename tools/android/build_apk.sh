#!/usr/bin/env bash
# Godot 4.4.1 project directory -> debug-signed installable Android APK, without Godot export templates.
#   build_apk.sh <godot_project_dir> <output.apk> [--package com.marbleworks.game] [--label NAME]
#                [--version-code N] [--version-name X] [--orientation portrait|landscape|...] [--abis arm64-v8a,armeabi-v7a]
#                [--compress-libs] [--no-run-check]
#   build_apk.sh --assets-dir <dir_with_res_tree> - <output.apk>     (skip the Godot step; used by setup/tests)
# Env: ANDR_HOME (default /opt/andr), GODOT_BIN (default /opt/gd/godot), GRADLE_NO_DAEMON=1, KEEP_WORK=1
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDR="${ANDR_HOME:-/opt/andr}"
GODOT="${GODOT_BIN:-/opt/gd/godot}"
SDK="$ANDR/sdk"; BT="$SDK/build-tools/34.0.0"
PKG=com.marbleworks.game; LABEL=""; VCODE=1; VNAME=1.0; ORIENT=""; ABIS="arm64-v8a,armeabi-v7a"; ASSETS_DIR=""; LEGACY=false; RUNCHECK=1
die() { echo "build_apk: $*" >&2; exit 1; }
usage() { sed -n '2,6p' "$0"; exit 2; }

POS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --package) PKG=$2; shift 2;;
    --label) LABEL=$2; shift 2;;
    --version-code) VCODE=$2; shift 2;;
    --version-name) VNAME=$2; shift 2;;
    --orientation) ORIENT=$2; shift 2;;
    --abis) ABIS=$2; shift 2;;
    --compress-libs) LEGACY=true; shift;;     # deflate .so in the APK (smaller download; extracted on install)
    --no-run-check) RUNCHECK=0; shift;;
    --assets-dir) ASSETS_DIR=$(realpath "$2"); shift 2;;
    -h|--help) usage;;
    *) POS+=("$1"); shift;;
  esac
done
[ ${#POS[@]} -eq 2 ] || usage
PROJ=${POS[0]}; OUT=$(realpath -m "${POS[1]}")
[[ "$PKG" =~ ^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$ ]] || die "bad --package '$PKG'"
[[ "$VCODE" =~ ^[0-9]+$ ]] || die "bad --version-code"
[ -n "$ASSETS_DIR" ] || { [ -f "$PROJ/project.godot" ] || die "no project.godot in '$PROJ'"; PROJ=$(realpath "$PROJ"); }

# ---- toolchain (first-time setup is automatic) ----
if [ ! -f "$ANDR/gradle_bin" ] || [ ! -x "$BT/aapt2" ] || [ ! -f "$ANDR/debug.keystore" ]; then
  [ -n "$ASSETS_DIR" ] && [ "${IN_SETUP:-}" = 1 ] || { echo "[build] toolchain missing -> running setup_android_toolchain.sh"; IN_SETUP=0 "$HERE/setup_android_toolchain.sh"; }
fi
GRADLE=$(cat "$ANDR/gradle_bin")

# ---- per-output work dir (persistent => incremental) ----
KEY=$(printf '%s' "$OUT" | sha1sum | cut -c1-8)
WORK="$ANDR/work/$(basename "${OUT%.apk}")-$KEY"
mkdir -p "$WORK"
T0=$(date +%s)

# ---- 1. Godot: import + pack (Linux 'pack only' preset, texture format ETC2/ASTC for mobile GPUs) ----
if [ -z "$ASSETS_DIR" ]; then
  STAMP=$( { (cd "$PROJ" && find . \( -path ./.godot -o -path ./.git -o -path ./android \) -prune -o -type f ! -name '*.apk' ! -name '*.aab' -print0 | LC_ALL=C sort -z | xargs -0 -r sha1sum); sha1sum "$HERE/build_apk.sh" "$HERE/extract_pck.py"; } | sha1sum | cut -d' ' -f1)
  if [ -f "$WORK/assets/project.binary" ] && [ "$(cat "$WORK/pack.stamp" 2>/dev/null)" = "$STAMP" ]; then
    echo "[build] godot project unchanged -> reusing packaged assets"
  else
    GV=$("$GODOT" --version 2>/dev/null | tail -1 || true)
    case "$GV" in 4.4.1.*) ;; *) die "Godot editor must be 4.4.1 (matches org.godotengine:godot:4.4.1.stable); got '$GV'";; esac
    mkdir -p "$WORK/proj"
    # mirror the project (keep our persistent .godot import cache); no rsync dependency
    find "$WORK/proj" -mindepth 1 -maxdepth 1 ! -name .godot -exec rm -rf {} +
    tar -C "$PROJ" --exclude=./.godot --exclude=./.git --exclude=./export_presets.cfg --exclude=./android --exclude='*.apk' --exclude='*.aab' -cf - . | tar -C "$WORK/proj" -xf -
    python3 - "$WORK/proj/project.godot" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
key = "textures/vram_compression/import_etc2_astc"
m = re.search(r'(?ms)^\[rendering\]\s*$(.*?)(?=^\[|\Z)', s)
if m:
    body = m.group(1)
    if re.search(r'(?m)^' + re.escape(key) + r'\s*=', body):
        nb = re.sub(r'(?m)^(' + re.escape(key) + r')\s*=.*$', r'\1=true', body)
    else:
        nb = body.rstrip("\n") + "\n" + key + "=true\n\n"
    s = s[:m.start(1)] + nb + s[m.end(1):]
else:
    s = s.rstrip("\n") + "\n\n[rendering]\n\n" + key + "=true\n"
open(p, "w", encoding="utf-8").write(s)
PY
    cat > "$WORK/proj/export_presets.cfg" <<'PRESET'
[preset.0]

name="PackOnly"
platform="Linux"
runnable=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path=""
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false

[preset.0.options]

custom_template/debug=""
custom_template/release=""
debug/export_console_wrapper=1
binary_format/embed_pck=false
texture_format/s3tc_bptc=false
texture_format/etc2_astc=true
binary_format/architecture="arm64"
PRESET
    echo "[build] godot import + export-pack"
    ( cd "$WORK/proj"
      timeout 600 "$GODOT" --headless --path . --import >"$WORK/godot-import.log" 2>&1 || { tail -30 "$WORK/godot-import.log"; die "godot --import failed"; }
      rm -f "$WORK/game.pck"
      timeout 600 "$GODOT" --headless --path . --export-pack PackOnly "$WORK/game.pck" >"$WORK/godot-export.log" 2>&1 || { tail -30 "$WORK/godot-export.log"; die "godot --export-pack failed"; }
    )
    [ -s "$WORK/game.pck" ] || { tail -30 "$WORK/godot-export.log"; die "no .pck produced"; }
    grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$WORK/godot-import.log" "$WORK/godot-export.log" | head -20 || true
    rm -rf "$WORK/assets.new"; mkdir -p "$WORK/assets.new"
    python3 "$HERE/extract_pck.py" "$WORK/game.pck" "$WORK/assets.new" --expect-major 4 --expect-minor 4
    [ -f "$WORK/assets.new/project.binary" ] || die "pck has no project.binary"
    printf '\0\0\0\0' > "$WORK/assets.new/_cl_"      # Godot's command-line file: argument count = 0
    rm -rf "$WORK/assets"; mv "$WORK/assets.new" "$WORK/assets"
    echo "$STAMP" > "$WORK/pack.stamp"
  fi
  ASSETS="$WORK/assets"
  SRC_GODOT="$WORK/proj/project.godot"
else
  ASSETS="$ASSETS_DIR"; SRC_GODOT=""
fi

# ---- 2. defaults from project.godot (label, orientation) ----
getsetting() { [ -n "$SRC_GODOT" ] && sed -n "s/^$1=\"\{0,1\}\([^\"]*\)\"\{0,1\}\s*\$/\1/p" "$SRC_GODOT" | head -1 || true; }
[ -n "$LABEL" ] || LABEL=$(getsetting 'config\/name')
[ -n "$LABEL" ] || LABEL=Marbleworks
if [ -z "$ORIENT" ]; then
  case "$(getsetting 'window\/handheld\/orientation')" in
    0) ORIENT=landscape;; 2) ORIENT=reverseLandscape;; 3) ORIENT=reversePortrait;;
    4) ORIENT=sensorLandscape;; 5) ORIENT=sensorPortrait;; 6) ORIENT=fullSensor;; *) ORIENT=portrait;;
  esac
  # NOTE: Godot's own default is landscape (0) and the setting is written as `window/handheld/orientation`; absent => portrait here.
fi

# ---- 3. Android Gradle project ----
GP="$WORK/gp"; mkdir -p "$GP"
tar -C "$HERE/template" --exclude=./app/build --exclude=./.gradle --exclude=./build --exclude=./app/gen-res -cf - . | tar -C "$GP" -xf -
python3 "$HERE/make_icon.py" "$GP/app/gen-res" >/dev/null   # deterministic; ~1s
python3 - "$GP/app/gen-res/values/strings.xml" "$LABEL" <<'PY'
import sys
from xml.sax.saxutils import escape
lbl = escape(sys.argv[2]).replace("'", "\\'").replace('"', '\\"')
open(sys.argv[1], "w", encoding="utf-8").write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <string name="godot_project_name_string">%s</string>\n</resources>\n' % lbl)
PY
echo "sdk.dir=$SDK" > "$GP/local.properties"
mkdir -p "$ANDR/gradle-home"
[ -f "$ANDR/gradle-home/gradle.properties" ] || printf 'org.gradle.caching=true\norg.gradle.daemon.idletimeout=1800000\n' > "$ANDR/gradle-home/gradle.properties"

GARGS=(--project-dir "$GP" -g "$ANDR/gradle-home" -q --console=plain :app:assembleRelease
  "-PappId=$PKG" "-PvCode=$VCODE" "-PvName=$VNAME" "-Porientation=$ORIENT" "-Pabis=$ABIS" "-PlegacyPackaging=$LEGACY"
  "-PassetsDir=$ASSETS" "-PgenResDir=$GP/app/gen-res" "-Pkeystore=$ANDR/debug.keystore")
[ "${GRADLE_NO_DAEMON:-0}" = 1 ] && GARGS+=(--no-daemon)
export ANDROID_HOME="$SDK" ANDROID_SDK_ROOT="$SDK"
echo "[build] gradle assembleRelease ($PKG, '$LABEL', v$VNAME/$VCODE, $ORIENT, $ABIS)"
if [ -f "$ANDR/.gradle_warm" ]; then   # caches warm: prefer offline (fast, deterministic); fall back to online
  "$GRADLE" "${GARGS[@]}" --offline 2> >(grep -v '^Picked up' >"$WORK/gradle.err") || { echo "[build] offline build failed (see $WORK/gradle.err), retrying online"; "$GRADLE" "${GARGS[@]}" 2> >(grep -v '^Picked up' >&2); }
else
  "$GRADLE" "${GARGS[@]}" 2> >(grep -v '^Picked up' >&2)
fi
APK="$GP/app/build/outputs/apk/release/app-release.apk"
[ -f "$APK" ] || die "gradle produced no APK"
mkdir -p "$(dirname "$OUT")"; cp -f "$APK" "$OUT"

# ---- 4. verify ----
echo "[verify] zipalign / signature"
"$BT/zipalign" -c -P 16 4 "$OUT" 2>/dev/null && echo "  zipalign: ok (4-byte; .so 16KB-aligned)" || { "$BT/zipalign" -c 4 "$OUT" && echo "  zipalign: ok (4-byte)"; }
"$BT/apksigner" verify --verbose --print-certs "$OUT" 2>&1 | grep -E 'Verifies|Verified using|Signer #1 certificate (DN|SHA-256)|ERROR' | sed 's/^/  /'
"$BT/aapt2" dump badging "$OUT" | grep -E "^package|^sdkVersion|^targetSdkVersion|^uses-permission|^launchable|^native-code|^application-label:" | sed 's/^/  /'
# Run the packaged assets/ tree (exactly what the engine will see via AAssetManager) with the desktop engine: project.binary-only project dir.
if [ "$RUNCHECK" = 1 ] && [ -z "$ASSETS_DIR" ]; then
  RC="$WORK/runcheck"; rm -rf "$RC"; mkdir -p "$RC"; unzip -q "$OUT" 'assets/*' -d "$RC"
  [ -f "$RC/assets/project.binary" ] && echo "  apk assets/project.binary present" || echo "  WARNING: assets/project.binary missing"
  if (cd "$RC/assets" && timeout 90 "$GODOT" --headless --path . --quit-after 10 >"$WORK/runcheck.log" 2>&1); then echo "  run-check: desktop engine ran the APK's assets tree OK (log: $WORK/runcheck.log)"
  else echo "  WARNING: run-check failed/timed out (see $WORK/runcheck.log); may be desktop-specific"; fi
  rm -rf "$RC"
fi
echo "[done] $OUT ($(du -h "$OUT" | cut -f1)) in $(( $(date +%s) - T0 ))s"
[ "${KEEP_WORK:-1}" = 1 ] || rm -rf "$WORK"
