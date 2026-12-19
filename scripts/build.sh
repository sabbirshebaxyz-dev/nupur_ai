#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
rm -rf _build
flutter create --platforms=android --org com.nupur --project-name nupur_ai _build
rm -rf _build/test
cp -r app_src/. _build/
[ -f assets/nupur.glb ] && cp assets/nupur.glb _build/assets/avatar/nupur.glb || true
python3 scripts/patch_android.py _build/android/app/src/main/AndroidManifest.xml
bash scripts/fetch_assets.sh _build/assets/avatar
cd _build
flutter pub get
flutter build apk --release
