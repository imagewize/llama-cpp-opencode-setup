# llama.cpp + Open Code Setup

Configuration, scripts and test logs for running [Open Code CLI](https://opencode.ai) against local models served by **llama.cpp** (`llama-server`) on Apple Silicon Macs.

This is the llama.cpp companion to [ollama-opencode-setup](https://github.com/imagewize/ollama-opencode-setup). Use that repo for models Ollama can serve; use this one for models Ollama can't (yet) run, such as sharded GGUFs with Engram tables.

> **Status (2026-12-17):** Qwen4-35B-A3B `UD-IQ2_XXS` runs on a 24 GB Mac Mini M4 Pro: ~47 tok/s generation, ~485 tok/s prompt processing at 18k tokens, tool use confirmed in Open Code. Small tests only; see [docs/QWEN4-35B-A3B.md](docs/QWEN4-35B-A3B.md) for results and caveats (memory not fully measured, 16 GB untested).

## Why a separate repo

- Ollama's registry refuses sharded GGUFs (`Ollama does not yet support pulling sharded GGUF via the registry`), and the Qwen4 Engram offload is only documented for llama.cpp / Unsloth Desktop.
- Ollama's own `qwen4:35b-a3b` tags are 36-37 GB, too big for a 16-24 GB Mac. Unsloth's dynamic 2-bit GGUF (`UD-IQ2_XXS`, 23.4 GB on disk, of which an ~11.5 GB Engram table is read sparsely from SSD) is the route reported to run on 16 GB.
- The server, flags and provider block differ from the Ollama setup, so it is documented separately.

## Quick Start

1. **Prerequisites:** `brew install llama.cpp` (needs a build with `qwen4exp` support; tested with 1.2.0, build 13368) and [Open Code CLI](https://opencode.ai).
2. **Download the model** (~23 GB, resumable): `scripts/download-model.sh` (files go to `~/models/`, override with `MODELS_DIR`).
3. **Serve it:** `scripts/serve-qwen4.sh` (OpenAI-compatible API on `127.0.0.1:8080`, 32k context).
4. **Wire Open Code:** symlink or copy [opencode.json](opencode.json) into your project, then pick `qwen4-35b-a3b` under the `llama-cpp` provider.

## What's Included

| Path | Purpose |
|---|---|
| [opencode.json](opencode.json) | Open Code provider config for `llama-server` |
| [scripts/download-model.sh](scripts/download-model.sh) | Resumable download of the Unsloth shards |
| [scripts/serve-qwen4.sh](scripts/serve-qwen4.sh) | Launch `llama-server` with the flags used in testing |
| [docs/QWEN4-35B-A3B.md](docs/QWEN4-35B-A3B.md) | Model notes and test results (hardware, memory, speed, tool use) |
| [CHANGELOG.md](CHANGELOG.md) | Release notes |

## Related

- [ollama-opencode-setup](https://github.com/imagewize/ollama-opencode-setup): the Ollama-based setup, model recommendations and Modelfiles.

## License

See [LICENSE.md](LICENSE.md).
