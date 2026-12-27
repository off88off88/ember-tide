#!/usr/bin/env bash
# 一次打包網頁版、Android、Windows。
# 需要：godot、Android SDK（ANDROID_HOME）、Java 17+、makensis，以及環境變數
# GODOT_ANDROID_KEYSTORE_RELEASE_PATH / _USER / _PASSWORD
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
mkdir -p build/web build/android build/windows
touch build/.gdignore
S="${XDG_CONFIG_HOME:-$HOME/.config}/godot/editor_settings-4.7.tres"
mkdir -p "$(dirname "$S")"
JH=${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}
[ -f "$S" ] || printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$S"
sed -i '/^export\/android\/\(java_sdk_path\|android_sdk_path\)/d' "$S"
sed -i "s#^\[resource\]#[resource]\nexport/android/java_sdk_path = \"$JH\"\nexport/android/android_sdk_path = \"$ANDROID_HOME\"#" "$S"
"$GODOT" --headless --import
for t in ${TARGETS:-Web Android Windows}; do
  "$GODOT" --headless --export-release "$t"
done
if [[ "${TARGETS:-Web Android Windows}" == *Windows* ]]; then
  (cd installer && makensis -V2 "-DVERSION=${VERSION:-1.0.0}" ember-tide.nsi)
fi
ls -la build build/*
