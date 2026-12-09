#!/usr/bin/env bash
# Negative tests of scripts/check_axioms.sh (Build Standard B06).
# Usage: bash scripts/negative-tests.sh        (writes evidence/negative-tests.log)
#
# The checker runs on crafted inputs in throwaway copies of the repository layout, so the result does not depend
# on the state of our real Lean sources. Fixtures are in tests/check_axioms/; the planted Lean files are stored
# there as *.lean.txt and get their .lean names only inside the throwaway copies.
#   good.log            one clean '#print axioms' report                      expected: pass (exit 0)
#   sorry.log           a report that lists sorryAx                           expected: fail (exit 1)
#   wrapped-extra.log   a list wrapped over three lines with an extra axiom   expected: fail (exit 1)
#   empty.log           a log with no report at all                           expected: fail (exit 1)
#   planted sources     `sorry` in a proof and an `axiom` declaration         expected: fail (exit 1), with exactly
#                       those two lines reported, and the mentions inside comments not counted
# Exit status: 0 when every case behaves as expected, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || { echo "negative-tests: cannot enter the repository root" >&2; exit 2; }

FIX=tests/check_axioms
OUT=evidence/negative-tests.log
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
mkdir -p evidence

# A throwaway repository: scripts/check_axioms.sh plus the given fixture sources under lean/.
make_root() { # dir, then pairs of fixture name and target path
  local dir="$1"; shift
  mkdir -p "$dir/scripts" "$dir/lean/DZTeardown" "$dir/lean/Audit"
  cp scripts/check_axioms.sh "$dir/scripts/check_axioms.sh"
  while [ $# -ge 2 ]; do cp "$FIX/$1" "$dir/$2"; shift 2; done
}
make_root "$TMP/clean"   Ok.lean.txt lean/DZTeardown/Ok.lean
make_root "$TMP/planted" Ok.lean.txt lean/DZTeardown/Ok.lean Bad.lean.txt lean/DZTeardown/Bad.lean Cheat.lean.txt lean/Audit/Cheat.lean

cases=0
bad=0
check() { # label, expected exit, actual exit
  cases=$((cases + 1))
  if [ "$2" -eq "$3" ]; then echo "as expected: $1 (exit $3)"
  else echo "MISMATCH: $1: expected exit $2, got $3"; bad=$((bad + 1)); fi
}

{
  echo "negative tests of scripts/check_axioms.sh, run $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "sha256 scripts/check_axioms.sh: $(sha256sum scripts/check_axioms.sh | cut -d' ' -f1)"
  echo "sha256 scripts/negative-tests.sh: $(sha256sum scripts/negative-tests.sh | cut -d' ' -f1)"
  for f in tests/check_axioms/*; do echo "sha256 $f: $(sha256sum "$f" | cut -d' ' -f1)"; done
  for name in good sorry wrapped-extra empty; do
    case "$name" in good) want=0 ;; *) want=1 ;; esac
    cp "$FIX/$name.log" "$TMP/$name.log"
    echo
    echo "=== input: $name.log ==="
    cat "$TMP/$name.log"
    echo "--- output ---"
    bash "$TMP/clean/scripts/check_axioms.sh" "$TMP/$name.log" > "$TMP/out.txt" 2>&1
    rc=$?
    sed "s#$TMP#<tmp>#g" "$TMP/out.txt"
    check "$name.log" "$want" "$rc"
  done

  echo
  echo "=== forbidden-token scan with planted 'sorry' and 'axiom' ==="
  for f in lean/DZTeardown/Bad.lean lean/Audit/Cheat.lean lean/DZTeardown/Ok.lean; do
    echo "--- $f"
    cat "$TMP/planted/$f"
  done
  echo "--- output ---"
  bash "$TMP/planted/scripts/check_axioms.sh" "$TMP/good.log" > "$TMP/out.txt" 2>&1
  rc=$?
  sed "s#$TMP#<tmp>#g" "$TMP/out.txt"
  check "planted sources" 1 "$rc"
  # The two planted lines must be the failures, and the mentions inside comments must not be.
  for want in "FAIL  lean/Audit/Cheat.lean:2:" "FAIL  lean/DZTeardown/Bad.lean:3:"; do
    cases=$((cases + 1))
    if grep -qF "$want" "$TMP/out.txt"; then echo "as expected: reported '$want'"
    else echo "MISMATCH: not reported: '$want'"; bad=$((bad + 1)); fi
  done
  for unwanted in "FAIL  lean/DZTeardown/Bad.lean:1:" "FAIL  lean/DZTeardown/Ok.lean"; do
    cases=$((cases + 1))
    if grep -qF "$unwanted" "$TMP/out.txt"; then echo "MISMATCH: comment counted as a hit: '$unwanted'"; bad=$((bad + 1))
    else echo "as expected: not reported: '$unwanted'"; fi
  done

  echo
  if [ "$bad" -eq 0 ]; then echo "NEGATIVE TESTS: PASS ($cases of $cases checks as expected)"
  else echo "NEGATIVE TESTS: FAIL ($bad of $cases checks not as expected)"; fi
} 2>&1 | tee "$OUT"

grep -q '^NEGATIVE TESTS: PASS' "$OUT"
