#!/bin/sh
# Installs what blood-stt needs, builds stt and downloads the model.
# Usage: sh install.sh [tiny|base|small] [nomodel]
set -eu
cd "$(dirname "$0")"
model=tiny
get_model=1
for a in "$@"; do
  case $a in nomodel) get_model= ;; *) model=$a ;; esac
done
pin=0.0.26
blood="${BLOOD_HOME:-$HOME/.blood}/bin/blood"

echo "[1/4] Clang 16+"
major() { clang -dumpversion 2>/dev/null | cut -d. -f1; }
if [ "$(major || true)" -lt 16 ] 2>/dev/null || ! command -v clang >/dev/null; then
  if command -v apt-get >/dev/null; then
    sudo apt-get update && sudo apt-get install -y clang curl
  else
    echo "Install Clang 16 or newer, then run this again." >&2
    exit 1
  fi
  [ "$(major)" -ge 16 ] || { echo "The installed Clang is older than 16." >&2; exit 1; }
fi

echo "[2/4] Blood $pin"
if ! { [ -x "$blood" ] && "$blood" --version 2>/dev/null | grep -q "$pin"; }; then
  tmp=$(mktemp)
  curl -fsSL -o "$tmp" "https://raw.githubusercontent.com/anomalyco/blood/v$pin/tools/install/install.sh"
  bash "$tmp" --version "$pin"
  rm -f "$tmp"
fi

echo "[3/4] Build stt"
"$blood" pkg fetch
"$blood" build -o stt

echo "[4/4] Model ggml-$model.bin"
if [ -n "$get_model" ] && [ ! -f "ggml-$model.bin" ]; then
  curl -fL -o "ggml-$model.bin.part" "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-$model.bin"
  mv "ggml-$model.bin.part" "ggml-$model.bin"
fi

echo
echo "Done. Try: ./stt ggml-$model.bin rekaman.wav --lang id"
