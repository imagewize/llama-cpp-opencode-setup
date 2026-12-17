#!/usr/bin/env bash
# Benchmark one llama-server config: load time, tok/s (short + ~18k-token prompt),
# page-ins (SSD paging) and vmmap memory summary. Used for the results in docs/QWEN4-35B-A3B.md.
# Usage: [NGL="-ngl auto"] [EXTRA="--spec-type draft-mtp --spec-draft-n-max 2"] scripts/bench.sh NAME [QUANT]
# Writes NAME.log / NAME.vmmap to $OUT (default ./bench-out). Server must not already be running.
# Simulate less RAM: build scripts/ram-hog.c (clang -O1 -o ram-hog scripts/ram-hog.c), run `./ram-hog 8`.
# Simulate a smaller GPU ceiling: NGL="-ngl auto" EXTRA="-fitt <18185 - budget MiB>" (needs -ngl auto, not 99).
set -uo pipefail
N=${1:?name}; QUANT=${2:-UD-IQ2_XXS}; NGL=${NGL:--ngl 99}; EXTRA=${EXTRA:-}
OUT=${OUT:-bench-out}; mkdir -p "$OUT"
M="${MODELS_DIR:-$HOME/models}/qwen4-35b-a3b-$QUANT/Qwen4-35B-A3B-$QUANT-00001-of-00002.gguf"
LONG_SRC=${LONG_SRC:-$HOME/code/ollama-opencode-setup/docs}
pin(){ vm_stat | awk '/Pageins/{gsub("\\.","",$2);print $2}'; }
sw(){ sysctl -n vm.swapusage | awk '{print $6}'; }
python3 -I - "$LONG_SRC" "$OUT/long.json" <<'P'
import sys,glob,json
t=''.join(open(f).read() for f in sorted(glob.glob(sys.argv[1]+'/*.md')))[:60000]
json.dump({'model':'q','max_tokens':300,'messages':[{'role':'user','content':t+'\n\n---\nIn 5 bullet points, summarize which models the documents above recommend and why.'}]},open(sys.argv[2],'w'))
P
llama-server -m "$M" --alias q -c 32768 $NGL -fa on --jinja --port 8080 -lv 4 $EXTRA > "$OUT/$N.log" 2>&1 &
SP=$!; s=$(date +%s)
until curl -s -m 2 localhost:8080/health | grep -q ok; do sleep 2; kill -0 $SP 2>/dev/null || { echo "$N: server died"; exit 1; }; done
echo "$N: healthy after $(( $(date +%s)-s ))s; swap used $(sw)"
req(){ curl -s -m 900 localhost:8080/v1/chat/completions -H 'Content-Type: application/json' -d "$1"; }
SHORT='{"model":"q","max_tokens":400,"messages":[{"role":"user","content":"Write a Python function that returns the n-th Fibonacci number iteratively, with a docstring."}]}'
tm(){ python3 -I -c "import json,sys;t=json.load(sys.stdin)['timings'];print('pp',t['prompt_n'],'tok @',round(t['prompt_per_second'],1),'/s | gen',t['predicted_n'],'tok @',round(t['predicted_per_second'],1),'/s')"; }
req "$SHORT" >/dev/null   # warm-up, not counted
p0=$(pin); echo -n "$N short: "; req "$SHORT" | tm; p1=$(pin); echo "$N short pageins: $(( (p1-p0)*16/1024 )) MB"
p0=$(pin); echo -n "$N long: "; req @"$OUT/long.json" | tm; p1=$(pin); echo "$N long pageins: $(( (p1-p0)*16/1024 )) MB"
echo "$N swap used after: $(sw)"
vmmap -summary $SP 2>/dev/null | grep -E 'Physical footprint|^mapped file|^TOTAL ' | cut -c1-120 | tee "$OUT/$N.vmmap"
kill $SP; wait $SP 2>/dev/null; echo "$N done"
