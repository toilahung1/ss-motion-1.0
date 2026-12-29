#!/usr/bin/env bash
set -euo pipefail
SCENE="${1:-examples/demo_scene.json}"
OUT="${2:-output.mp4}"

if [[ "$(uname -s)" == "Darwin" ]]; then
  if [[ ! -x "bin/ss-motion" ]]; then
    bash ./build.sh
  fi
  ./bin/ss-motion "$SCENE" "$OUT"
else
  python3 ss_motion.py "$SCENE" "$OUT"
fi
