#!/usr/bin/env bash
# Tests of scripts/check_statements.sh, without Lean. It must accept evidence/axioms.log as recorded, also when called
# from another folder with a relative path, and reject: a copy of that log in which one statement is weakened, one in
# which the index type Fin 2 of exists_two_generators becomes Fin 3, one with an extra line after the axiom reports,
# a log without #check output, a missing log and a missing golden file.
# Usage: bash tests/test_statements.sh [SCRIPT]   (SCRIPT defaults to scripts/check_statements.sh)
set -u
cd "$(dirname "$0")/.." || exit 2
ROOT="$PWD"
SCRIPT="${1:-scripts/check_statements.sh}"
case "$SCRIPT" in /*) ;; *) SCRIPT="$ROOT/$SCRIPT" ;; esac
LOG="evidence/axioms.log"
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
FAILS=0
N=0

expect() {  # NAME EXPECTED-EXIT PATTERN ARGS...
  local name="$1" want="$2" pat="$3" out rc
  shift 3
  N=$((N + 1))
  out="$(bash "$SCRIPT" "$@" 2>&1)"; rc=$?
  if [ "$rc" -eq "$want" ] && printf '%s\n' "$out" | grep -q -- "$pat"; then
    echo "ok    $name (exit $rc)"
  else
    echo "FAIL  $name: exit $rc, expected $want and a line matching '$pat'"
    printf '%s\n' "$out" | tail -5
    FAILS=$((FAILS + 1))
  fi
}
bad() { echo "FAIL  $*"; N=$((N + 1)); FAILS=$((FAILS + 1)); }

[ -f "$LOG" ] || { echo "test_statements: FAIL ($LOG is missing)"; exit 1; }

expect "case 1: the recorded log matches the golden file" 0 "STATEMENTS: PASS" "$LOG"

# Case 2: weaken the first statement of Audit/Axioms.lean by adding a conjunct to its first line.
awk 'done == 0 && /^@/ { print $0 " ∧ True"; done = 1; next } { print }' "$LOG" > "$TMP/weakened.log"
expect "case 2: a changed statement is rejected" 1 "STATEMENTS: FAIL" "$TMP/weakened.log"

# Case 3: a log with axiom reports but no #check output.
printf '%s\n' "== lake env lean Audit/Axioms.lean ==" "'Foo.bar' depends on axioms: [propext]" "exit=0" > "$TMP/no-checks.log"
expect "case 3: a log without #check output is rejected" 1 "no #check output" "$TMP/no-checks.log"

expect "case 4: a missing log is rejected" 1 "does not exist" "$TMP/missing.log"

# Case 5: two generators become three. The log must show the binder type, or the case cannot run.
sed 's/Fin 2 →/Fin 3 →/' "$LOG" > "$TMP/fin3.log"
if cmp -s "$LOG" "$TMP/fin3.log"; then
  bad "case 5: the log shows no 'Fin 2 →', so the number of generators is not pinned (binder types not printed?)"
else
  expect "case 5: Fin 2 replaced by Fin 3 in exists_two_generators is rejected" 1 "STATEMENTS: FAIL" "$TMP/fin3.log"
fi

# Case 6: a line after the axiom reports of Audit/Axioms.lean (as from a #check placed after the reports).
awk '/^== lake env lean Audit\/AxiomsExtras\.lean ==$/ && done == 0 { print "@DZTeardown.planted : True"; done = 1 } { print }' \
  "$LOG" > "$TMP/after.log"
expect "case 6: a line after the axiom reports is compared too" 1 "AFTER-REPORT @DZTeardown.planted" "$TMP/after.log"

expect "case 7: a missing golden file is rejected" 1 "does not exist" "$LOG" "$TMP/no-such-golden.txt"

# Case 8: called from another folder with a relative path to a copy of the log.
cp "$LOG" "$TMP/copy.log"
N=$((N + 1))
out="$(cd "$TMP" && bash "$SCRIPT" copy.log 2>&1)"; rc=$?
if [ "$rc" -eq 0 ] && printf '%s\n' "$out" | grep -q "STATEMENTS: PASS"; then
  echo "ok    case 8: a relative log path is read from the caller's folder (exit 0)"
else
  echo "FAIL  case 8: exit $rc, expected 0 and STATEMENTS: PASS"; printf '%s\n' "$out" | tail -3; FAILS=$((FAILS + 1))
fi

if [ "$FAILS" -eq 0 ]; then
  echo "test_statements: PASS ($N of $N cases)"
  exit 0
fi
echo "test_statements: FAIL ($FAILS of $N cases failed)"
exit 1
