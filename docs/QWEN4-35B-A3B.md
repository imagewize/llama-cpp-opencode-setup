# Qwen4 35B-A3B on llama.cpp

Alibaba's Qwen4 35B-A3B: mixture-of-experts, ~3B active parameters per token, vision + tools + thinking, 1M context window, Engram table. See the [Ollama library page](https://ollama.com/library/qwen4:35b-a3b) and [Unsloth's GGUFs](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF).

## Why not Ollama

| Route | Size | Result on a 24 GB Mac |
|---|---|---|
| `ollama pull qwen4:35b-a3b` (q4_K_M / nvfp4 MLX) | 36-37 GB | Not attempted: exceeds memory (default GPU ceiling ~17 GB) |
| `ollama pull hf.co/unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS` | 23.4 GB | **Fails**: "Ollama does not yet support pulling sharded GGUF via the registry" (Ollama 0.40.23, tested 2026-12-17) |
| `llama-server` + Unsloth `UD-IQ2_XXS` | 23.4 GB (2 shards: 11.9 GB + 11.5 GB) | **Works** on 24 GB: loads in ~20 s, 44-48 tok/s, tool use confirmed (see Results) |

Quant sizes (Unsloth, total of both shards): IQ1_S 21.3 GB, IQ1_M 22.3 GB, IQ2_XXS 23.4 GB, IQ2_M 26.6 GB, Q2_K_XL 27.7 GB, IQ3_XXS 28.7 GB, Q3_K_XL 30.9 GB, IQ4_XS 32.0 GB.

Origin of this test: a [video](https://www.youtube.com/watch?v=aK1Mi2gYZYc) reporting Qwen4 35B-A3B running on a 16 GB Mac Mini with Unsloth's dynamic 2-bit quant, llama.cpp and the Pi agent harness. That claim is the hypothesis under test, not a result.

## Test setup

- Hardware: Mac Mini M4 Pro, 24 GB unified memory, default GPU wired limit (`iogpu.wired_limit_mb` = 0). llama.cpp reports the Metal device budget as **18,186 MiB** (74% of RAM).
- llama.cpp 1.2.0 (build 13368, Homebrew); quant `UD-IQ2_XXS` (Unsloth); context 32,768; thinking on (default); 4 server slots
- Flags: `-c 32768 -ngl 99 -fa on --jinja` (+ `--spec-type draft-mtp --spec-draft-n-max 2` for MTP runs)
- Tooling: [scripts/bench.sh](../scripts/bench.sh) (short 400-token generation + 18,132-token prompt with 300-token generation, page-ins via `vm_stat`, `vmmap -summary`) and [scripts/ram-hog.c](../scripts/ram-hog.c) (wires N GB of RAM)
- The machine was in normal use: Chrome, VS Code, a Lima/Virtualization VM etc. were running, and **system swap was already 5.6-8.4 GB used** before and during every run (not caused by the model)

## Results (tested 2026-12-17)

### Speed and memory per configuration

Generation tok/s is short prompt (400 tokens) / 18,132-token context (300 tokens). Page-ins are data read from SSD during the request (short / long).

| Config | Gen tok/s | Prompt tok/s (18k) | Page-ins (short / long) | Notes |
|---|---|---|---|---|
| **24 GB, no MTP** (3 samples) | 45.1, 44.2, 47.3-47.9 / 42.3, 42.5, 44.4 | 479, 463, 485 | 41 / 2,103 MB; 106 / 1,967 MB | baseline, `-ngl 99` all 42 layers on GPU |
| **24 GB + MTP** (`draft-mtp`, n-max 2) | **60.5 / 51.4** | 422 | 69 / 2,286 MB | draft acceptance 0.76-0.77, mean accepted length 2.5; ~1.3x short, ~1.2x at 18k |
| 16 GB sim, **RAM only** (8 GB wired, GPU uncapped) | 47.1 / 43.6 | 444 (first request 6 tok/s, cold) | 2,695 / 18,752 MB | swap rose 5.6 -> 8.4 GB |
| 16 GB sim, **GPU cap only** (~11,000 MiB budget) | 43.3 / 42.1 | 440 | 140 / 424 MB | llama.cpp fit moved expert tensors to CPU; kept 32k context |
| 16 GB sim, **RAM + GPU cap** | **22.5 / 27.6** | **196** | 5,871 / 35,363 MB | heavy paging; usable but slow, prefill of 18k tokens ~93 s |

### Memory layout (from llama.cpp's own breakdown, 24 GB, `-ngl 99`, 32k ctx)

| Where | Size | What |
|---|---|---|
| GPU (Metal) | 10,578 MiB | weights (MTL0_Mapped 10,245 + 333) |
| GPU | 1,052 MiB | KV cache 800 (640 + 160) + recurrent state 252 |
| GPU | 201 MiB | compute buffer |
| **GPU total** | **11,832 MiB** (of the 18,186 MiB budget) | |
| Host (CPU-mapped) | 10,987 MiB | **the Engram table**: exactly shard 2 (11,520,258,240 bytes), memory-mapped from SSD, not copied to GPU |
| Host | 273 MiB | other CPU tensors |

- Process `footprint`: 1.8-2.0 GB (anonymous memory only). `vmmap`: **mapped file 22.0 GB virtual, ~12.7-13.1 GB resident** after the tests; weights and Engram are file-backed, so RSS/footprint understate the true working set (~13 GB).
- Steady-state decode barely pages (41-106 MB per 400-token generation); most SSD reads happen during long-prompt prefill (~2 GB for 18k tokens when memory is free; 19-35 GB under the 16 GB simulation).
- With the GPU capped to ~11,000 MiB (`-fitt 7185 -ngl auto`), llama.cpp offloaded 41 layers, ~9.7 GiB weights on GPU, and kept the rest on CPU.

### Tool use and quality (limited)

| Test | Result |
|---|---|
| Raw API tool call (`write_file`) | Pass: `finish_reason: tool_calls`, valid JSON arguments |
| Open Code end-to-end (`llama-cpp` provider, no MTP) | Pass, 49 s: created `hello.py`, renamed `add` to `sum_two` in `mathutil.py`, updated `main.py`, ran both scripts successfully |
| Summary of 60 KB of docs | First bullet correct (M1 16GB pick `ministral-3:8b-32k`); output capped at 300 tokens, rest not checked |

The Open Code test above was without MTP; the later [task comparison](../compare/README.md) ran with MTP (3/3 pass). No quality benchmark was run.

## Tokens per second: Qwen4 vs qwen3-coder (same Mac, same prompts, 2026-12-17)

Short = 400-token generation from a ~30-token prompt; 18k = ~18k-token prompt, 300-token generation. All measured today with the same prompts (llama.cpp `timings` / Ollama `eval_duration`).

| Model / runtime | Config | Gen tok/s short | Gen tok/s 18k | Prompt tok/s 18k |
|---|---|---|---|---|
| Qwen4 35B-A3B, llama.cpp | UD-IQ2_XXS, **MTP** | **60.5** | **51.4** | 422 |
| Qwen4 35B-A3B, llama.cpp | UD-IQ2_XXS, no MTP (3 runs) | 44.2-47.9 | 42.3-44.4 | 463-485 |
| Qwen4 35B-A3B, llama.cpp | simulated 16 GB (RAM + GPU cap) | 22.5 | 27.6 | 196 |
| qwen3-coder:30b-32k, Ollama | default GPU limit, 19% CPU / 81% GPU, 21 GB | 16.9-18.5 (2 runs) | 14.6 | 72.5 |

Qwen4 with MTP is ~3.5x qwen3-coder on generation and ~6x on long-prompt processing on this machine. The repo's older "~34.5 tok/s" for qwen3-coder was measured on 2026-06-28 with the **base** `qwen3-coder:30b` (default 4k context, no spill); the 32k variant at the default GPU ceiling measures about half that today. A raised `iogpu.wired_limit_mb` run was not repeated.

### Versus cloud models (published figures)

| Model (Artificial Analysis page) | Output speed (tok/s) | Intelligence Index |
|---|---|---|
| Claude Haiku 5.5 | 255 | 37 |
| DeepSeek V4.1 Flash | 233 | 41 |
| Claude Sonnet 5.5 | 146 | 55 |
| Claude Opus 5.5 | 113 | 59 |
| Qwen4 35B A3B (cloud-hosted, full precision) | 108 | 25 |
| DeepSeek V4 Pro 0813 | 91 | 23 |
| GPT-6.2 Sol | 67 | 57 |
| GPT-6.3 Astra | 60 | 64 |

Source: each model's page on [Artificial Analysis](https://artificialanalysis.ai/models/claude-sonnet-5-5) (`/models/<slug>`: `claude-sonnet-5-5`, `claude-opus-5-5`, `claude-haiku-5-5`, `gpt-6-3-astra`, `gpt-6-2-sol`, `deepseek-v4-1-flash`, `deepseek-v4-pro`, `qwen4-35b-a3b`), fetched 2026-12-17. Speeds are AA's headline "Output speed", averaged over the previous 5 days.

**These are not like-for-like with the local numbers.** AA measures output tokens (including reasoning tokens) divided by total request time **including time to first token**, over API endpoints whose effort setting is the page default. My local figures are decode-only tok/s from the server's own timings, which exclude time to first token and flatter local models. Third-party blogs quote different values for the same models (for example Sonnet 5.5 anywhere from ~103 to ~149 tok/s depending on effort setting), so treat single numbers as approximate. The Intelligence Index is AA's composite quality score for that model; the local Qwen4 here is a 2-bit quant of the same model, so it should score below the 25 shown.

So local Qwen4 + MTP (60.5 decode-only) sits around GPT-6.x's published speed and below Claude Sonnet 5.5 (146) and DeepSeek V4.1 Flash (233), while its Intelligence Index (25 at full precision) is less than half of Sonnet 5.5's (55) and well below GPT-6.3 Astra (64). Speed is not the gap; quality is.

See [compare/README.md](../compare/README.md) for the end-to-end Open Code task comparison (3/3 vs 3/3 pass; 192 s vs 1,207 s total).

## Expected vs. measured speed

Unsloth's page reports MTP decoding of 1.2-1.4x and, for `UD-Q4_K_XL`, ~91 tok/s on an M5 Max (128 GB) without MTP, ~118 tok/s with. This M4 Pro has roughly half that memory bandwidth, so 44-48 tok/s without MTP and ~60 with MTP is consistent. I did not see the video's own figures, only its description ("surprisingly usable speeds"); any specific number from it is unchecked here.

## Reports from the video comments (unverified)

From the YouTube comments on the source video, relayed by the repo owner (not reproduced here):
- One commenter reports running it on a **16 GB Mac Mini with "2 bit"** at **~80 tok/s**, but hitting the context limit "after a few prompts". The engine is named as "splash engine" in the paste; I don't know what that refers to, and the Mac model and quant are not given. 80 tok/s is well above the 44-60 tok/s measured here on an M4 Pro, so treat it as unconfirmed.
- The video's author replied that the fix is to **lower the KV-cache precision** via a llama.cpp flag (or a GUI such as Unsloth's app). In llama.cpp that is `-ctk q8_0 -ctv q8_0` (types listed by `llama-server --help`). **Not tested here**; it would shrink the 1,052 MiB KV + recurrent state (at 32k context) and is the first thing to try for a real 16 GB machine.

## Caveats

- **The 16 GB runs are simulations on 24 GB hardware**, not a real 16 GB Mac. The RAM squeeze (8 GB wired) leaves ~16 GB for everything, but the OS/apps on this machine already had GBs in swap. The GPU cap (11,000 MiB) was my estimate of a 16 GB Mac's Metal budget; if it scales like this Mac (74%), a 16 GB machine would get ~12,100 MiB, enough for the full 11,832 MiB at 32k. Unverified.
- Unsloth recommends different quants per memory size: **UD-IQ2_XXS for 12 GB, UD-Q3_K_XL for 16 GB, UD-IQ4_XS for 24 GB, UD-Q4_K_XL for 32 GB+**. I tested the smallest (12 GB-class) quant only; the 24 GB pick (32 GB download) was not tried. Unsloth's own quality table: IQ2_XS 93.8% vs IQ4_XS 95.2% accuracy, KLD 0.16 vs 0.05.
- Unsloth's llama.cpp recipe also uses `--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`; both flags exist in this build but were not tried.
- Single runs per configuration (3 for baseline); no variance estimate. One prompt type each.
- Thinking is on by default (`reasoning_content` returned); not tuned.

## Verdict

Runs well on a 24 GB Mac Mini: ~45-48 tok/s, ~60 tok/s with MTP, tool use works in Open Code, ~11.8 GiB GPU. That is faster than the Ollama models recorded in [ollama-opencode-setup](https://github.com/imagewize/ollama-opencode-setup) on this machine (`qwen3-coder:30b-32k` ~34.5 tok/s). The 16 GB case is plausible but unproven: the simulation held ~43-47 tok/s when only one of the two limits applied and dropped to ~23-28 tok/s with both. Next steps: real 16 GB hardware, `UD-IQ4_XS` on 24 GB, a longer agentic Open Code task with MTP.
