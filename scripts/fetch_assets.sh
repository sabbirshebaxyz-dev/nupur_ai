#!/usr/bin/env bash
set -e
DEST="${1:-_build/assets/avatar}"
mkdir -p "$DEST"
curl -fsSL https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js -o "$DEST/three.min.js"
curl -fsSL https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/loaders/GLTFLoader.js -o "$DEST/GLTFLoader.js"
echo "assets ok"
