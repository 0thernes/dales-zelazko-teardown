#!/usr/bin/env bash
# Determinism check (Build Standard B03): runs the Python checks twice with their fixed seeds and requires
# byte-identical output. Every random draw in experiments/test_graded_models.py uses an explicit seed; the
# printed values include the measurements of the control test, which depend on its seed.
# Usage: bash tests/test_determinism.sh. Writes nothing in the repository (python -B: no bytecode cache).
# PYTHON chooses the interpreter, as in scripts/dev.sh; otherwise the one that `dev.sh python-info` reports.
set -u
cd "$(dirname "$0")/.." || exit 2
PY="${PYTHON:-}"
[ -n "$PY" ] || PY="$(bash scripts/dev.sh python-info 2>/dev/null | sed -n 's/^python=\([^ ]*\) .*/\1/p')"
[ -n "$PY" ] || { echo "test_determinism: FAIL (no Python 3 found)"; exit 1; }
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT

rc=0
for i in 1 2; do
  "$PY" -I -B experiments/test_graded_models.py > "$TMP/run$i.txt" 2>&1 || { echo "FAIL  run $i exited nonzero"; rc=1; }
done
h1="$(sha256sum < "$TMP/run1.txt" | cut -c1-64)"
h2="$(sha256sum < "$TMP/run2.txt" | cut -c1-64)"
echo "run 1: $(wc -l < "$TMP/run1.txt" | tr -d ' ') lines of output, sha256 $h1"
echo "run 2: $(wc -l < "$TMP/run2.txt" | tr -d ' ') lines of output, sha256 $h2"
if [ "$h1" != "$h2" ]; then
  echo "FAIL  the two runs printed different output:"
  diff "$TMP/run1.txt" "$TMP/run2.txt" | head -20
  rc=1
fi
if [ "$rc" -eq 0 ]; then
  echo "test_determinism: PASS (two runs with the same seeds, identical output)"
  exit 0
fi
echo "test_determinism: FAIL"
exit 1
