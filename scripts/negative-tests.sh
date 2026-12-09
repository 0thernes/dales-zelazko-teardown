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
#   unterminated.log    a wrapped list that never closes                      expected: fail (exit 1)
#   bracket-name.log    a name holding ']' before a wrapped list that names   expected: fail (exit 1)
#                       sorryAx on its last line
#   report-in-list.log  an open list followed by the next report              expected: fail (exit 1)
#   names-ok.log        the two reports that planted Audit/Names.lean asks    expected: pass (exit 0)
#                       for, one with Lean's 'info:' prefix
#   missing-report.log  one of those two reports missing                      expected: fail (exit 1)
#   extra-report.log    a third report that no #print axioms line asks for    expected: fail (exit 1)
#   error-line.log      both reports and a Lean error line                    expected: fail (exit 1)
#   planted sources     `sorry` in a proof, an `axiom` declaration, a         expected: fail (exit 1), with exactly
#                       `set_option` that skips kernel checking, and seven    those lines reported; the mentions
#                       other spellings (Spell.lean: axiom after other code,  inside comments and a pretty-printer
#                       sorryAx, attribute [extern], decide +native, a        option (Ok.lean) not counted
#                       plain set_option)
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
make_root "$TMP/clean"   Ok.lean.txt lean/DZTeardown/Ok.lean Names.lean.txt lean/Audit/Names.lean
make_root "$TMP/planted" Ok.lean.txt lean/DZTeardown/Ok.lean Bad.lean.txt lean/DZTeardown/Bad.lean Cheat.lean.txt lean/Audit/Cheat.lean \
  Skip.lean.txt lean/DZTeardown/Skip.lean Spell.lean.txt lean/DZTeardown/Spell.lean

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
  for name in good sorry wrapped-extra empty unterminated bracket-name report-in-list names-ok missing-report \
              extra-report error-line; do
    case "$name" in good|names-ok) want=0 ;; *) want=1 ;; esac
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
  echo "=== forbidden-token scan with planted 'sorry', 'axiom', 'set_option' and other spellings ==="
  for f in lean/DZTeardown/Bad.lean lean/Audit/Cheat.lean lean/DZTeardown/Skip.lean lean/DZTeardown/Spell.lean \
           lean/DZTeardown/Ok.lean; do
    echo "--- $f"
    cat "$TMP/planted/$f"
  done
  echo "--- output ---"
  bash "$TMP/planted/scripts/check_axioms.sh" "$TMP/good.log" > "$TMP/out.txt" 2>&1
  rc=$?
  sed "s#$TMP#<tmp>#g" "$TMP/out.txt"
  check "planted sources" 1 "$rc"
  # The planted lines must be the failures; the mentions inside comments and the pretty-printer option must not be.
  for want in "FAIL  lean/Audit/Cheat.lean:2:" "FAIL  lean/DZTeardown/Bad.lean:3:" "FAIL  lean/DZTeardown/Skip.lean:2:" \
              "FAIL  lean/DZTeardown/Spell.lean:2:" "FAIL  lean/DZTeardown/Spell.lean:3:" "FAIL  lean/DZTeardown/Spell.lean:4:" \
              "FAIL  lean/DZTeardown/Spell.lean:5:" "FAIL  lean/DZTeardown/Spell.lean:6:" "FAIL  lean/DZTeardown/Spell.lean:7:" \
              "FAIL  lean/DZTeardown/Spell.lean:8:"; do
    cases=$((cases + 1))
    if grep -qF "$want" "$TMP/out.txt"; then echo "as expected: reported '$want'"
    else echo "MISMATCH: not reported: '$want'"; bad=$((bad + 1)); fi
  done
  for unwanted in "FAIL  lean/DZTeardown/Bad.lean:1:" "FAIL  lean/DZTeardown/Skip.lean:1:" "FAIL  lean/DZTeardown/Spell.lean:1:" \
                  "FAIL  lean/DZTeardown/Ok.lean"; do
    cases=$((cases + 1))
    if grep -qF "$unwanted" "$TMP/out.txt"; then echo "MISMATCH: comment counted as a hit: '$unwanted'"; bad=$((bad + 1))
    else echo "as expected: not reported: '$unwanted'"; fi
  done

  echo
  if [ "$bad" -eq 0 ]; then echo "NEGATIVE TESTS: PASS ($cases of $cases checks as expected)"
  else echo "NEGATIVE TESTS: FAIL ($bad of $cases checks not as expected)"; fi
} 2>&1 | tee "$OUT"

grep -q '^NEGATIVE TESTS: PASS' "$OUT"
