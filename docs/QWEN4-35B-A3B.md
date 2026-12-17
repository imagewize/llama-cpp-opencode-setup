# Qwen4 35B-A3B on llama.cpp

Alibaba's Qwen4 35B-A3B: mixture-of-experts, ~3B active parameters per token, vision + tools + thinking, 1M context window, Engram table. See the [Ollama library page](https://ollama.com/library/qwen4:35b-a3b) and [Unsloth's GGUFs](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF).

## Why not Ollama

| Route | Size | Result on a 24 GB Mac |
|---|---|---|
| `ollama pull qwen4:35b-a3b` (q4_K_M / nvfp4 MLX) | 36-37 GB | Not attempted: exceeds memory (default GPU ceiling ~17 GB) |
| `ollama pull hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS` | 23.4 GB | **Fails**: "Ollama does not yet support pulling sharded GGUF via the registry" (Ollama 0.40.23, tested 2026-12-17) |
| `llama-server` + Unsloth `UD-IQ2_XXS` | 23.4 GB (2 shards: 11.9 GB + ~11.5 GB Engram, per sizes on Hugging Face) | **Pending** |

Quant sizes (Unsloth, total of both shards): IQ1_S 21.3 GB, IQ1_M 22.3 GB, IQ2_XXS 23.4 GB, IQ2_M 26.6 GB, Q2_K_XL 27.7 GB, IQ3_XXS 28.7 GB, Q3_K_XL 30.9 GB, IQ4_XS 32.0 GB.

Origin of this test: a [video](https://www.youtube.com/watch?v=aK1Mi2gYZYc) reporting Qwen4 35B-A3B running on a 16 GB Mac Mini with Unsloth's dynamic 2-bit quant, llama.cpp and the Pi agent harness. That claim is the hypothesis under test, not a result.

## Test setup (planned)

- Hardware: Mac Mini M4 Pro, 24 GB unified memory, default GPU wired limit (`iogpu.wired_limit_mb` = 0)
- llama.cpp 1.2.0 (build 13368, Homebrew), `scripts/serve-qwen4.sh` (`-c 32768 -ngl 99 -fa on --jinja`)
- Quant: `UD-IQ2_XXS`

## Results

**Pending.** To fill in after the download completes (date, measured values only):

| Metric | Value |
|---|---|
| Loads at all | pending |
| Load time (cold / warm) | pending |
| Resident memory / GPU offload | pending |
| Does the Engram shard stay on SSD (page-in behaviour) | pending |
| Generation speed, short prompt (tok/s) | pending |
| Generation speed, long prompt (tok/s) | pending |
| Tool-call round trip via Open Code (`llama-cpp` provider) | pending |
| Multi-file edit task in Open Code | pending |
| Verdict / recommendation | pending |
