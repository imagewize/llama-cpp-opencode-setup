#!/usr/bin/env bash
# Serve Qwen4-35B-A3B with llama-server (OpenAI-compatible API on :8080).
# Usage: scripts/serve-qwen4.sh [QUANT] [CTX]    (defaults: UD-IQ2_XXS, 32768)
# Open Code connects via the `llama-cpp` provider in opencode.json.
# MTP speculative decoding is on by default (~1.2-1.3x faster decoding, tested 2026-12-17);
# set MTP=0 to disable. Extra llama-server args can be passed via EXTRA.
set -euo pipefail
QUANT="${1:-UD-IQ2_XXS}"
CTX="${2:-32768}"
MODELS_DIR="${MODELS_DIR:-$HOME/models}"
DIR="$MODELS_DIR/qwen4-35b-a3b-$QUANT"
# Point at shard 1; llama.cpp finds shard 2 (Engram table) next to it.
exec llama-server \
  -m "$DIR/Qwen4-35B-A3B-$QUANT-00001-of-00002.gguf" \
  --alias qwen4-35b-a3b \
  --host 127.0.0.1 --port "${PORT:-8080}" \
  -c "$CTX" -ngl 99 -fa on --jinja \
  $([ "${MTP:-1}" = 1 ] && echo "--spec-type draft-mtp --spec-draft-n-max 2") \
  ${EXTRA:-}
