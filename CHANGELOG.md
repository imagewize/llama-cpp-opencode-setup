# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- Initial repo scaffold: `opencode.json` (`llama-cpp` provider, `qwen4-35b-a3b`), `scripts/download-model.sh`, `scripts/serve-qwen4.sh`, README, CLAUDE.md
- `docs/QWEN4-35B-A3B.md`: model notes and test results

### Test Results
- Qwen4-35B-A3B `UD-IQ2_XXS` on Mac Mini M4 Pro 24 GB (2026-12-17, llama.cpp build 13368, 32k ctx): loads in ~20 s; generation 47.3-47.9 tok/s (short), 44.4 tok/s at 18k context; prompt processing 485 tok/s at 18k tokens
- Tool call via raw API passes; Open Code end-to-end (create file + multi-file rename, ran both scripts) passes in 49 s
- Memory only partly measured (weights are mmapped); 16 GB not tested; MTP not enabled

### Notes
- llama.cpp 1.2.0 (build 13368) installed via Homebrew; includes `qwen4exp` architecture, MTP and Engram handling
- `ollama pull hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS` fails (Ollama 0.40.23: sharded GGUFs unsupported), which is why this repo exists
