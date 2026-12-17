# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- Initial repo scaffold: `opencode.json` (`llama-cpp` provider, `qwen4-35b-a3b`), `scripts/download-model.sh`, `scripts/serve-qwen4.sh`, README, CLAUDE.md
- `docs/QWEN4-35B-A3B.md`: model notes, full test results, caveats

### Test Results (2026-12-17, Mac Mini M4 Pro 24 GB, llama.cpp build 13368, `UD-IQ2_XXS`, 32k ctx)
- Loads in ~20 s cold, 2-4 s warm. Generation 44-48 tok/s (short), 42-44 tok/s at 18k context; prompt processing ~460-485 tok/s at 18k tokens
- MTP (`--spec-type draft-mtp --spec-draft-n-max 2`): 60.5 tok/s short, 51.4 tok/s at 18k (~1.3x / ~1.2x); draft acceptance 0.76-0.77
- Memory: 11,832 MiB on GPU (10,578 weights + 1,052 KV/state + 201 compute) of an 18,186 MiB budget; 10,987 MiB Engram (shard 2) memory-mapped on the host; `vmmap` mapped-file resident ~13 GB; steady-state decode pages <110 MB per 400 tokens
- Simulated 16 GB (on 24 GB hardware): RAM squeeze only 47.1 / 43.6 tok/s; GPU cap ~11,000 MiB only 43.3 / 42.1 tok/s; both together 22.5 / 27.6 tok/s with 35 GB of page-ins during an 18k prefill
- Tool call via raw API passes; Open Code end-to-end (create file + multi-file rename, ran both scripts) passes in 49 s (without MTP)
- Unverified reports from the video comments recorded in the doc (80 tok/s on 16 GB; KV-cache quantization suggested), not reproduced
- Not done: real 16 GB hardware, KV-cache quantization (`-ctk/-ctv`), `UD-Q3_K_XL`/`UD-IQ4_XS` quants, Open Code with MTP, quality benchmarks, `--lazy-mode`

### Comparison vs qwen3-coder (2026-12-17)
- `compare/` (new): three Open Code tasks with test-graded fixtures (bug fix, multi-file refactor, feature from spec) and `compare/run.sh` driver; results in `compare/results/2026-12-17/`
- Qwen4 35B-A3B (llama.cpp, MTP) vs `qwen3-coder:30b-32k` (Ollama, 19% CPU spill): both 3/3 pass; total 192 s vs 1,207 s (6.3x); tool calls 12 vs 23 (t2), 4 vs 13 (t3)
- tok/s table measured on the same prompts: Qwen4+MTP 60.5 / 51.4 (short / 18k) vs qwen3-coder 16.9-18.5 / 14.6; prompt processing at 18k 422 vs 72.5 tok/s
- Harness findings (documented in `compare/README.md`): `opencode run` hangs on an open stdin (needs `< /dev/null`); Open Code Grep/Glob need ripgrep in `~/.cache/opencode/bin` (and a working `rg`: `brew reinstall pcre2` fixed a dangling-symlink break)

### Added (benchmarking)
- `scripts/bench.sh`, `scripts/ram-hog.c`; `scripts/serve-qwen4.sh` now enables MTP by default (`MTP=0` to disable, `EXTRA` for extra flags)

### Notes
- llama.cpp 1.2.0 (build 13368) installed via Homebrew; includes `qwen4exp` architecture, MTP and Engram handling
- `ollama pull hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS` fails (Ollama 0.40.23: sharded GGUFs unsupported), which is why this repo exists
