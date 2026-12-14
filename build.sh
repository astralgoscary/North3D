#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
godot --headless --path north --import
godot --headless --path north --export-release Android "$PWD/build/north.apk"
python3 fix_manifest.py
zipalign -P 16 -f 4 build/typed.apk build/aligned.apk
apksigner sign --ks "${NORTH_KEYSTORE:?Set NORTH_KEYSTORE to your Android keystore path}" --out build/North3D.apk build/aligned.apk
apksigner verify --verbose build/North3D.apk
zipalign -c -P 16 4 build/North3D.apk
