#!/usr/bin/env bash
# BUZZ WAR - one-step Android debug build.
#   tools/build_android.sh            -> ../out/android/buzzwar.apk
#   tools/build_android.sh /some/dir  -> /some/dir/buzzwar.apk
set -euo pipefail

export JAVA_HOME=/home/sandbox/jdk17
export ANDROID_HOME=/home/sandbox/android-sdk
export ANDROID_SDK_ROOT=$ANDROID_HOME
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/platform-tools:$PATH"
GODOT=${GODOT:-$HOME/bin/Godot_v4.8-stable_linux.x86_64}

cd "$(dirname "$0")/.."
OUT="${1:-../out/android}"
mkdir -p "$OUT"

"$GODOT" --headless --path . --export-debug "Android" "$OUT/buzzwar.apk"

echo "--- built: $OUT/buzzwar.apk"
ls -la "$OUT/buzzwar.apk"
"$ANDROID_HOME/build-tools/36.1.0/aapt2" dump badging "$OUT/buzzwar.apk" | grep -E "^package|^sdkVersion|^native-code"
"$ANDROID_HOME/build-tools/36.1.0/apksigner" verify --print-certs "$OUT/buzzwar.apk" | head -2
