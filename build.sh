#!/usr/bin/env bash
set -euo pipefail
mkdir -p bin
echo "[SS-Motion 1.0] Compiling zero-Chrome native binary (Swift + CoreGraphics + VideoToolbox)..."
swiftc -O -whole-module-optimization src/main.swift -o bin/ss-motion
strip -x bin/ss-motion 2>/dev/null || true
ls -lh bin/ss-motion
echo "Build complete! Run: ./bin/ss-motion examples/demo_scene.json output.mp4"
