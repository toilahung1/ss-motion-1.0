#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "[SS-Motion AI Director] Installing base model + creating scalesize-director:latest..."
if ! command -v ollama >/dev/null 2>&1; then
  echo "Ollama chưa được cài đặt. Tải miễn phí tại: https://ollama.com/download"
  exit 1
fi
ollama pull qwen3-vl:4b-instruct
ollama pull bge-m3:latest || true
ollama create scalesize-director:latest -f Modelfile
echo "Done! Model scalesize-director:latest (62 cycles / 64 Gold exemplars / 96.9 avg score) is ready."
