#!/usr/bin/env bash
# Golden check of the statements of our kernel-checked theorems (Build Standard B08). `just axioms` records in
# evidence/axioms.log the `#check` output of lean/Audit/Axioms.lean and lean/Audit/AxiomsExtras.lean: the full
# statement of every declaration whose axioms it reports. This script extracts that output and compares it,
# line by line, with tests/golden/statements.txt. A changed statement (an added hypothesis, a weaker
# conclusion, a renamed declaration) makes the check fail, although the kernel would accept the weaker theorem.
# Usage:
#   bash scripts/check_statements.sh [LOG] [GOLDEN]   compare (defaults: evidence/axioms.log, tests/golden/statements.txt)
#   bash scripts/check_statements.sh --print [LOG]    print the extracted statements; after an intended change,
#                                                     review them and write them to the golden file
# Exit status: 0 when the statements match, 1 when they differ or the log has none, 2 on a usage error.
set -u
cd "$(dirname "$0")/.." || exit 2
MODE=compare
if [ "${1:-}" = "--print" ]; then MODE=print; shift; fi
LOG="${1:-evidence/axioms.log}"
GOLDEN="${2:-tests/golden/statements.txt}"

# The #check output of each Audit file follows its "== lake env lean Audit/... ==" header and comes before its
# first axiom report (a line that starts with a single quote). Everything else in the log is left out.
extract() {
  tr -d '\r' < "$1" | awk -v q="'" '
    /^== lake env lean Audit\// { insec = 1; inrep = 0; print; next }
    /^== / || /^exit=/ || /^end / { insec = 0; next }
    insec && index($0, q) == 1 { inrep = 1; next }
    insec && !inrep { print }
  '
}

if [ ! -f "$LOG" ]; then
  echo "FAIL  $LOG does not exist (run just axioms first)"
  echo "STATEMENTS: FAIL"
  exit 1
fi
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
extract "$LOG" > "$TMP/actual"
if [ "$MODE" = print ]; then cat "$TMP/actual"; exit 0; fi

lines="$(grep -c '' "$TMP/actual")"
decls="$(grep -c '^[^ =]' "$TMP/actual")"   # a declaration's statement starts in column 0; headers start with =
if [ "$decls" -eq 0 ]; then
  echo "FAIL  no #check output found in $LOG"
  echo "STATEMENTS: FAIL"
  exit 1
fi
if [ ! -f "$GOLDEN" ]; then
  echo "FAIL  $GOLDEN does not exist"
  echo "STATEMENTS: FAIL"
  exit 1
fi
echo "sha256 $GOLDEN: $(sha256sum "$GOLDEN" | cut -d' ' -f1)"
if cmp -s "$TMP/actual" "$GOLDEN"; then
  echo "STATEMENTS: PASS ($decls statements in $lines lines, identical to $GOLDEN)"
  exit 0
fi
echo "FAIL  the statements in $LOG differ from $GOLDEN (lines marked < are the golden ones):"
diff "$GOLDEN" "$TMP/actual" | head -40
echo "STATEMENTS: FAIL"
exit 1
