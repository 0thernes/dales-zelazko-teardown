#!/usr/bin/env bash
# Tests of scripts/check_statements.sh, without Lean. It must accept evidence/axioms.log as recorded and reject
# a copy of that log in which one statement is weakened, a log without #check output, and a missing log.
# Usage: bash tests/test_statements.sh [SCRIPT]   (SCRIPT defaults to scripts/check_statements.sh)
set -u
cd "$(dirname "$0")/.." || exit 2
SCRIPT="${1:-scripts/check_statements.sh}"
LOG="evidence/axioms.log"
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
FAILS=0
N=0

expect() {  # NAME EXPECTED-EXIT PATTERN LOG
  local out rc
  N=$((N + 1))
  out="$(bash "$SCRIPT" "$4" 2>&1)"; rc=$?
  if [ "$rc" -eq "$2" ] && printf '%s\n' "$out" | grep -q -- "$3"; then
    echo "ok    $1 (exit $rc)"
  else
    echo "FAIL  $1: exit $rc, expected $2 and a line matching '$3'"
    printf '%s\n' "$out" | tail -5
    FAILS=$((FAILS + 1))
  fi
}

[ -f "$LOG" ] || { echo "test_statements: FAIL ($LOG is missing)"; exit 1; }

expect "case 1: the recorded log matches the golden file" 0 "STATEMENTS: PASS" "$LOG"

# Case 2: weaken the first statement of Audit/Axioms.lean by adding a conjunct to its first line.
awk 'done == 0 && /^@/ { print $0 " ∧ True"; done = 1; next } { print }' "$LOG" > "$TMP/weakened.log"
expect "case 2: a changed statement is rejected" 1 "STATEMENTS: FAIL" "$TMP/weakened.log"

# Case 3: a log with axiom reports but no #check output.
printf '%s\n' "== lake env lean Audit/Axioms.lean ==" "'Foo.bar' depends on axioms: [propext]" "exit=0" > "$TMP/no-checks.log"
expect "case 3: a log without #check output is rejected" 1 "no #check output" "$TMP/no-checks.log"

expect "case 4: a missing log is rejected" 1 "does not exist" "$TMP/missing.log"

if [ "$FAILS" -eq 0 ]; then
  echo "test_statements: PASS ($N of $N cases)"
  exit 0
fi
echo "test_statements: FAIL ($FAILS of $N cases failed)"
exit 1
