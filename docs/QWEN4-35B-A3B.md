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

## Test setup (planned)

- Hardware: Mac Mini M4 Pro, 24 GB unified memory, default GPU wired limit (`iogpu.wired_limit_mb` = 0)
- llama.cpp 1.2.0 (build 13368, Homebrew), `scripts/serve-qwen4.sh` (`-c 32768 -ngl 99 -fa on --jinja`)
- Quant: `UD-IQ2_XXS`

## Results

Tested 2026-12-17 on Mac Mini M4 Pro 24 GB (default GPU limit), llama.cpp 1.2.0 (build 13368), `UD-IQ2_XXS`, `scripts/serve-qwen4.sh` (`-c 32768 -ngl 99 -fa on --jinja`, 4 slots, thinking on by default).

| Metric | Value |
|---|---|
| Loads at all | Yes |
| Load time (shards just downloaded; page cache likely warm) | ~20 s to healthy |
| Prompt processing | 485 tok/s on an 18,132-token prompt; 50-81 tok/s on 4-42 token prompts (too short to be meaningful) |
| Generation, short prompt | 47.3-47.9 tok/s (2 runs, 382-400 tokens) |
| Generation, 18k-token context | 44.4 tok/s (300 tokens) |
| Tool call, raw API (`write_file`) | Pass: `finish_reason: tool_calls`, valid JSON arguments, 46.0 tok/s |
| Open Code end-to-end (`llama-cpp` provider) | Pass, 49 s: created `hello.py`, renamed `add` to `sum_two` in `mathutil.py`, updated `main.py`, ran both scripts successfully |
| Summary of 60 KB of docs | Correct first bullet (M1 16GB pick `ministral-3:8b-32k`); output capped at 300 tokens, so rest not checked |

### Memory (limited measurement)

- `footprint` for the server process: **1.86 GB** (anonymous memory); RSS 2.4-2.7 GB. The 23 GB of weights are memory-mapped, file-backed pages that `footprint`/RSS do not count, so these numbers do **not** show the true working set.
- System-wide `vm.swapusage` showed 4.3 GB used (of 5.1 GB) after the tests. I did not capture it before the run, so this is not attributed to the model.
- Not measured: peak resident weights, whether the Engram shard is paged from SSD, GPU vs CPU split. The server log at default verbosity has no offload summary. llama.cpp warned that Flash Attention for one layer fell back to CPU ("Flash Attention over K/V rows not supported, set to disabled").

### Caveats

- Small tests: one prompt each, no quality benchmark. "Tool use works" means these two tasks, not agentic reliability.
- The MTP block (`blk.40.nextn.*`) was reported unused, so speculative decoding was not enabled; speed above is without MTP.
- Thinking is on by default (`reasoning_content` is returned alongside `content`); not tuned.
- The video's 16 GB claim was **not** tested; this ran on 24 GB.

### Verdict

Runs comfortably on a 24 GB Mac Mini, ~47 tok/s and passing tool use in Open Code. That is faster than every Ollama model recorded in [ollama-opencode-setup](https://github.com/imagewize/ollama-opencode-setup) on this machine (`qwen3-coder:30b-32k` ~34.5 tok/s). Needs a longer agentic test and a proper memory measurement before recommending as the default.
