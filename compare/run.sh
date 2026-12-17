#!/usr/bin/env bash
# Run the 3 fixture tasks through Open Code with one model and grade them with the tests.
# Usage: compare/run.sh LABEL PROVIDER/MODEL [OUTDIR]
#   e.g. compare/run.sh qwen4 llama-cpp/qwen4-35b-a3b      (server must already be running on :8080)
#        compare/run.sh qwen3coder ollama/qwen3-coder:30b-32k
#        compare/run.sh mistral ollama/mistral-small3.2:24b-32k
# Each task: fresh copy of the fixture, 600 s cap, then `python3 -m unittest`; also checks the
# model did not edit the test file. Results: OUTDIR/LABEL/summary.tsv plus per-task logs.
set -uo pipefail
LABEL=${1:?label}; MODEL=${2:?provider/model}; OUT=${3:-compare-out}
HERE=$(cd "$(dirname "$0")" && pwd); W="$OUT/$LABEL"; rm -rf "$W"; mkdir -p "$W"; W=$(cd "$W" && pwd)
prompt(){ case "$1" in
 t1-bugfix) echo "The tests in this directory fail. Fix the bugs in textutil.py so all tests pass. Do not modify the test file. Run the tests to verify.";;
 t2-refactor) echo "Rename get_user to fetch_user and change its signature to fetch_user(user_id, *, include_deleted=False): users with deleted=True return None unless include_deleted is True. Update all callers. Do not modify test_users.py. Run the tests to verify.";;
 t3-feature) echo "Implement lru.py according to SPEC.md so that all tests in test_lru.py pass. Do not modify the tests. Run the tests to verify.";;
esac; }
printf 'task\tseconds\ttests\ttests_edited\ttool_calls\ttimed_out\n' > "$W/summary.tsv"
for T in t1-bugfix t2-refactor t3-feature; do
  D="$W/$T"; cp -R "$HERE/fixtures/$T" "$D"
  cat > "$D/opencode.json" <<J
{"\$schema":"https://opencode.ai/config.json","provider":{
 "llama-cpp":{"npm":"@ai-sdk/openai-compatible","name":"llama.cpp","options":{"baseURL":"http://127.0.0.1:8080/v1"},"models":{"qwen4-35b-a3b":{"name":"qwen4"}}},
 "ollama":{"npm":"@ai-sdk/openai-compatible","name":"Ollama","options":{"baseURL":"http://localhost:11434/v1"},"models":{"qwen3-coder:30b-32k":{"name":"qwen3-coder"},"mistral-small3.2:24b-32k":{"name":"mistral-small"}}}}}
J
  before=$(shasum "$D"/test_*.py | shasum | cut -c1-12)
  s=$(date +%s)
  (cd "$D" && perl -e 'alarm 600; exec @ARGV' opencode run -m "$MODEL" "$(prompt $T)" < /dev/null > "$D/opencode.log" 2>&1)  # </dev/null: opencode waits on an open stdin otherwise; rc=$?
  secs=$(( $(date +%s)-s ))
  after=$(shasum "$D"/test_*.py | shasum | cut -c1-12)
  res=$(cd "$D" && python3 -m unittest 2>&1 | tail -1)
  tools=$(sed 's/\x1b\[[0-9;]*m//g' "$D/opencode.log" | grep -cE '^(← |\$ |→ |✱ |% )')
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$T" "$secs" "$res" "$([ "$before" = "$after" ] && echo no || echo YES)" "$tools" "$([ $rc -eq 142 ] && echo yes || echo no)" | tee -a "$W/summary.tsv"
done
