#!/usr/bin/env bash
# Negative tests of the public command boundaries (Build Standard B06). scripts/dev.sh must reject an unknown
# command, an unknown setup stack and a malformed release version with exit status 2 before doing anything,
# and scripts/check_axioms.sh must fail on a log that does not exist. Nothing is built, installed or tagged.
# Usage: bash tests/test_dev_cli.sh
set -u
cd "$(dirname "$0")/.." || exit 2
FAILS=0
N=0

expect() {  # NAME EXPECTED-EXIT PATTERN COMMAND...
  local name="$1" want="$2" pat="$3" out rc
  shift 3
  N=$((N + 1))
  out="$("$@" 2>&1)"; rc=$?
  if [ "$rc" -eq "$want" ] && printf '%s\n' "$out" | grep -q -- "$pat"; then
    echo "ok    $name (exit $rc)"
  else
    echo "FAIL  $name: exit $rc, expected $want and a line matching '$pat'"
    printf '%s\n' "$out" | tail -3
    FAILS=$((FAILS + 1))
  fi
}

expect "dev.sh rejects an unknown command" 2 "unknown command 'no-such-command'" \
  bash scripts/dev.sh no-such-command
expect "dev.sh rejects an unknown setup stack" 2 "unknown stack 'no-such-stack'" \
  bash scripts/dev.sh setup no-such-stack
expect "dev.sh rejects a malformed release version" 2 "usage: dev.sh release X.Y.Z" \
  bash scripts/dev.sh release 1.2
expect "check_axioms.sh fails on a log that does not exist" 1 "does not exist" \
  bash scripts/check_axioms.sh "evidence/no-such-log-$$.log"

if [ "$FAILS" -eq 0 ]; then
  echo "test_dev_cli: PASS ($N of $N cases)"
  exit 0
fi
echo "test_dev_cli: FAIL ($FAILS of $N cases failed)"
exit 1
