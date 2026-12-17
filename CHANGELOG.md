# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- Initial repo scaffold: `opencode.json` (`llama-cpp` provider, `qwen4-35b-a3b`), `scripts/download-model.sh`, `scripts/serve-qwen4.sh`, README, CLAUDE.md
- `docs/QWEN4-35B-A3B.md`: model notes with test results **pending**

### Notes
- llama.cpp 1.2.0 (build 13368) installed via Homebrew; includes `qwen4exp` architecture, MTP and Engram handling
- `ollama pull hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS` fails (Ollama 0.40.23: sharded GGUFs unsupported), which is why this repo exists
