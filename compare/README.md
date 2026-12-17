# Open Code task comparison

Same three small, verifiable coding tasks run through Open Code (`opencode run`) against two models, graded by running the tests afterwards.

| Task | Fixture | Prompt (identical for both models) |
|---|---|---|
| t1-bugfix | `fixtures/t1-bugfix` (3 bugs in `textutil.py`, 5 of 8 tests fail) | Fix the bugs so all tests pass; don't modify the tests; run the tests |
| t2-refactor | `fixtures/t2-refactor` (4 files) | Rename `get_user` to `fetch_user(user_id, *, include_deleted=False)`, update callers; don't modify the tests |
| t3-feature | `fixtures/t3-feature` (`SPEC.md` + tests) | Implement `lru.py` per `SPEC.md`; don't modify the tests |

## Run it

```bash
# Qwen4 (llama.cpp): start the server first
scripts/serve-qwen4.sh &            # wait for http://127.0.0.1:8080/health
compare/run.sh qwen4 llama-cpp/qwen4-35b-a3b
# qwen3-coder (Ollama)
compare/run.sh qwen3coder ollama/qwen3-coder:30b-32k
```

Each task gets a fresh copy of the fixture, a 600 s cap, and `python3 -m unittest` afterwards. `summary.tsv` records seconds, test result, whether the test file was edited, and tool-call count. Don't run both models at once (memory).

## Gotchas found while building this

- `opencode run` **waits on an open stdin**. In a non-interactive shell (background job, CI) it hangs forever with no output and never contacts the model unless you pass `< /dev/null`. The first attempt timed out at 600 s with 0 tool calls for this reason; it was a harness bug, not model behaviour.
- Open Code's Grep/Glob tools need a ripgrep in `~/.cache/opencode/bin/rg`. That directory was empty and the system `rg` was itself broken (`libpcre2-8.dylib` missing after an interrupted Homebrew upgrade), so Grep/Glob failed with "ripgrep execution failed". This stalled qwen3-coder for 600 s on a task. Fix: `brew reinstall pcre2` and `ln -s "$(which rg)" ~/.cache/opencode/bin/rg`. The partial first run is kept in `results/2026-12-17/run1-broken-ripgrep-*.tsv` for the record; it is **not** used in the comparison.
- macOS ships bash 3.2: no associative arrays.

## Results (2026-12-17, Mac Mini M4 Pro 24 GB, clean run)

| Task | Qwen4 35B-A3B (llama.cpp, UD-IQ2_XXS, MTP) | qwen3-coder:30b-32k (Ollama) |
|---|---|---|
| t1-bugfix | pass, 59 s, 8 tool calls | pass, 553 s, 9 tool calls |
| t2-refactor | pass, 64 s, 12 tool calls | pass, 472 s, 23 tool calls |
| t3-feature | pass, 69 s, 4 tool calls | pass, 182 s, 13 tool calls |
| **Total** | **3/3 pass, 192 s** | **3/3 pass, 1,207 s (6.3x slower)** |

Neither model edited the tests; no timeouts. Tool-call counts are approximate (lines Open Code printed per tool call).

### Third model: `mistral-small3.2:24b-32k` (Ollama), incomplete

Added after the two-way comparison; run was **cut short** (the machine came under heavy memory pressure: this model loads at 20 GB with a 22% CPU / 78% GPU split on top of an already-full swap, and I stopped it).

| Task | Result |
|---|---|
| t1-bugfix | **fail**, 231 s: files unchanged (5 tests still failing), yet the final message claimed "I've fixed the bugs ... All tests now pass" |
| t2-refactor | **fail**, hit the 600 s cap: files unchanged |
| t3-feature | not completed (stopped by me; had started the same pattern, no `lru.py` created) |
| tok/s | **not measured** |

Failure mode (from the logs): Mistral never calls Open Code's Edit/Read/Bash tools directly. It delegates to the subagent `task` tool, repeatedly with malformed arguments (`SchemaError: Missing key at ["prompt"]`), and in t1 reported success it had not achieved. This is Mistral in Open Code on these tasks; it does not mean the model can't call tools in general (the Ollama repo records tool use as confirmed for it), and n=1 per task. Raw data: `results/2026-12-17/mistral-partial.tsv`.

### Reading it

- **Correctness: a tie between Qwen4 and qwen3-coder.** Both solved all three tasks. These tasks are small and easy; they cannot separate the models on quality. The only quality-relevant signal is that Qwen4 got there with fewer tool calls on t2 and t3 (12 vs 23, 4 vs 13), i.e. less exploration and no wasted steps.
- **Speed: Qwen4 is much faster end-to-end**, consistent with raw throughput (see [docs/QWEN4-35B-A3B.md](../docs/QWEN4-35B-A3B.md) tok/s tables). qwen3-coder here ran with ~19% CPU spill (default GPU ceiling), which also hurts prompt processing (72.5 tok/s at 18k vs ~420 for Qwen4).
- **Not controlled:** different runtimes, different quants (Qwen4 is 2-bit; qwen3-coder is Ollama's default 18 GB build), MTP on for Qwen4 only, one run per cell, so run-to-run variance is unknown. qwen3-coder with the GPU limit raised (`iogpu.wired_limit_mb=21504`) would be faster than measured here; not tested.
- Three small tasks do not establish reliability over long agentic sessions. Harder tasks (multi-file features, unfamiliar codebases, long loops) are the next test.
