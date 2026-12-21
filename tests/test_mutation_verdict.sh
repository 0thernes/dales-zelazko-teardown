#!/usr/bin/env bash
# Test the classifier with fixtures, including misleading nonzero exits.
set -eu
cd "$(dirname "$0")/.."
source scripts/mutation-verdict.sh
out=$(mktemp)
trap 'rm -f "$out"' EXIT
count=0
check() {
  local want="$1" test="$2" arg="$3" status="$4" actual
  printf '%b\n' "$5" > "$out"
  if expected_failure "$test" "$arg" "$status" "$out"; then actual=catch; else actual=reject; fi
  count=$((count + 1))
  if [ "$actual" != "$want" ]; then
    echo "test_mutation_verdict: FAIL (case $count expected $want, got $actual)"
    exit 1
  fi
}
check catch t_py example 1 'ASSERTION FAILED example\r'
check reject t_py example 1 'ASSERTION FAILED different'
check reject t_py example 1 'ImportError: unavailable dependency'
check reject t_py example 1 'RuntimeError: unexpected exception'
check reject t_py example 1 'ASSERTION FAILED example\nanother error'
for rc in 0 2 3 126 127 137 139; do
  check reject t_py example "$rc" 'ASSERTION FAILED example'
done
check catch t_negative '' 1 'NEGATIVE TESTS: FAIL (1 of 26 checks not as expected)'
check reject t_negative '' 1 'test_replay: FAIL (1 of 6 cases)'
check reject unknown '' 1 'test_dev_python: FAIL'
check reject t_replay '' 1 ''
check catch t_determinism '' 1 'FAIL  the two runs printed different output:\ntest_determinism: FAIL'
check reject t_determinism '' 1 'FAIL  run 1 exited nonzero\nFAIL  the two runs printed different output:\ntest_determinism: FAIL'
echo "test_mutation_verdict: PASS ($count cases)"
