#!/usr/bin/env bash
# One-time (idempotent) setup of the offline-ish Android build toolchain.
# Everything lands in $ANDR_HOME (default /opt/andr). Needs only: repo1.maven.org,
# dl.google.com (Google Maven + SDK zips), plugins.gradle.org, services.gradle.org (only if no gradle).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDR="${ANDR_HOME:-/opt/andr}"
SDK="$ANDR/sdk"
DL="$ANDR/dl"
BT_VER=34.0.0
PLATFORM=android-34
mkdir -p "$DL" "$SDK/platforms" "$SDK/build-tools"

fetch() { # url sha1 outfile
  local url=$1 sha=$2 out=$3
  if [ -f "$out" ] && [ "$(sha1sum "$out" | cut -d' ' -f1)" = "$sha" ]; then return 0; fi
  echo "[setup] downloading $url"
  curl -fsSL --retry 3 -o "$out.part" "$url"
  [ "$(sha1sum "$out.part" | cut -d' ' -f1)" = "$sha" ] || { echo "sha1 mismatch for $url" >&2; exit 1; }
  mv "$out.part" "$out"
}

# --- Android SDK pieces (real ones from dl.google.com; sha1 from repository2-3.xml) ---
if [ ! -f "$SDK/platforms/$PLATFORM/android.jar" ]; then
  fetch https://dl.google.com/android/repository/platform-34-ext7_r03.zip 1f2e9478d6a7601425ceaa553311dc43191f103d "$DL/platform-34.zip"
  t=$(mktemp -d -p "$DL"); unzip -q "$DL/platform-34.zip" -d "$t"; rm -rf "$SDK/platforms/$PLATFORM"; mv "$t/android-34" "$SDK/platforms/$PLATFORM"; rm -rf "$t"
fi
if [ ! -x "$SDK/build-tools/$BT_VER/aapt2" ]; then
  fetch https://dl.google.com/android/repository/build-tools_r34-linux.zip d6d58e0c6925a9e4d9a541e84cd1f405c2f9d2a9 "$DL/build-tools-34.zip"
  t=$(mktemp -d -p "$DL"); unzip -q "$DL/build-tools-34.zip" -d "$t"; rm -rf "$SDK/build-tools/$BT_VER"; mv "$t/android-14" "$SDK/build-tools/$BT_VER"; rm -rf "$t"
fi

# --- Gradle ---
GRADLE_BIN="${GRADLE_BIN:-}"
if [ -z "$GRADLE_BIN" ]; then
  if [ -x /opt/gradle/bin/gradle ]; then GRADLE_BIN=/opt/gradle/bin/gradle
  elif [ -x "$ANDR/gradle-8.14.3/bin/gradle" ]; then GRADLE_BIN="$ANDR/gradle-8.14.3/bin/gradle"
  else
    curl -fsSL --retry 3 -o "$DL/gradle-8.14.3-bin.zip" https://services.gradle.org/distributions/gradle-8.14.3-bin.zip
    unzip -q -o "$DL/gradle-8.14.3-bin.zip" -d "$ANDR"; GRADLE_BIN="$ANDR/gradle-8.14.3/bin/gradle"
  fi
fi
echo "$GRADLE_BIN" > "$ANDR/gradle_bin"

# --- Debug keystore (standard Android debug credentials: development key, NOT a release credential) ---
if [ ! -f "$ANDR/debug.keystore" ]; then
  keytool -genkeypair -keystore "$ANDR/debug.keystore" -storepass android -keypass android \
    -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10950 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

# --- Warm the Gradle cache (AGP, androidx, Godot AAR, kotlin-stdlib) with the template ---
if [ ! -f "$ANDR/.gradle_warm" ]; then
  W=$(mktemp -d); mkdir -p "$W/assets"; echo -n > "$W/assets/.keep"
  ok=0
  for attempt in 1 2 3 4; do   # Maven Central occasionally answers 429 under parallel downloads
    if ANDR_HOME="$ANDR" IN_SETUP=1 "$HERE/build_apk.sh" --assets-dir "$W/assets" - "$W/warm.apk" --label Warm >"$W/warm.log" 2>&1; then ok=1; break; fi
    echo "[setup] warm-up attempt $attempt failed, retrying in $((attempt*20))s"; tail -5 "$W/warm.log" >&2; sleep $((attempt*20))
  done
  [ $ok = 1 ] || { echo "[setup] Gradle warm-up failed; see $W/warm.log" >&2; exit 1; }
  rm -rf "$W"; touch "$ANDR/.gradle_warm"
fi
echo "[setup] toolchain ready in $ANDR"
