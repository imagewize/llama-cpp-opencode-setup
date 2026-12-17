#!/usr/bin/env bash
# Download a Qwen4-35B-A3B quant (sharded GGUF) from Unsloth on Hugging Face.
# Usage: scripts/download-model.sh [QUANT]   (default: UD-IQ2_XXS)
# Files land in $MODELS_DIR/qwen4-35b-a3b-<QUANT>/ (default ~/models). Resumable.
set -euo pipefail
QUANT="${1:-UD-IQ2_XXS}"
MODELS_DIR="${MODELS_DIR:-$HOME/models}"
DEST="$MODELS_DIR/qwen4-35b-a3b-$QUANT"
BASE="https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/$QUANT"
mkdir -p "$DEST"
for n in 1 2; do
  f="Qwen4-35B-A3B-$QUANT-0000$n-of-00002.gguf"
  echo "==> $f"
  curl -L -C - --fail --progress-bar -o "$DEST/$f" "$BASE/$f"
done
echo "Done: $DEST"
