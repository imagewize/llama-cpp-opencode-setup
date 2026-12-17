# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

Documentation, scripts and config for running Open Code CLI against local models served by **llama.cpp** (`llama-server`). It is the companion to `~/code/ollama-opencode-setup` (Ollama-based). Not application code; meant to be symlinked or copied into other projects.

## Key Files

- `opencode.json`: `llama-cpp` provider (`http://127.0.0.1:8080/v1`) and model list. Update when adding models.
- `scripts/serve-qwen4.sh`: the exact `llama-server` flags used in testing. Keep docs in sync with it.
- `scripts/download-model.sh`: resumable shard download; model weights live outside the repo (`~/models`), `*.gguf` is gitignored.
- `docs/QWEN4-35B-A3B.md`: model notes and dated test results.

## Conventions

- Log test results with date, hardware, llama.cpp build, quant, context, memory, tok/s and tool-use outcome. Never record a result that was not measured.
- Update `README.md` and `CHANGELOG.md` with every change; cross-link to `ollama-opencode-setup` where relevant.

## Git Commit Rules

- **Always use atomic commits**: one logical change per commit.
- **Never add "Co-authored-by: Claude" or any AI attribution** to commit messages.
