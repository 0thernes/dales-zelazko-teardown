#!/usr/bin/env bash
# Golden check of the statements of our kernel-checked theorems and of the definitions they use (Build Standard B08).
# `just axioms` records in evidence/axioms.log the output of lean/Audit/Axioms.lean and lean/Audit/AxiomsExtras.lean.
# Before their axiom reports, those files print, with binder types shown (set_option pp.funBinderTypes true):
#   - with #check, the full statement of every declaration whose axioms they report;
#   - with #print, the definitions those statements use (wordProducts, HasLeftDecomposition, HasFiniteCodim,
#     JointlyQuasinilpotent, FinitelyQuasinilpotent), body included, and with #check the two equations of wordProducts.
# This script extracts that output and compares it, line by line, with tests/golden/statements.txt. A changed
# statement (an added hypothesis, a weaker conclusion, another index type, a renamed declaration) or a changed
# definition makes the check fail, although the kernel would accept the weaker theorem. Output that follows the first
# axiom report of a file (a #check placed after the reports, or an error) is kept too, marked AFTER-REPORT, so it is
# compared as well. The two Replay guards of Table 2 are not in this log: their statements are pinned by the SHA-256
# of lean/Audit/Replay.lean that scripts/replay.sh writes to evidence/replay.log.
# Usage:
#   bash scripts/check_statements.sh [LOG] [GOLDEN]   compare (defaults: evidence/axioms.log, tests/golden/statements.txt)
#   bash scripts/check_statements.sh --print [LOG]    print the extracted statements; after an intended change,
#                                                     review them and write them to the golden file
#   A relative LOG or GOLDEN given on the command line is read from the folder this script was called from.
# Exit status: 0 when the statements match, 1 when they differ or the log has none, 2 on a usage error.
set -u
CALLER_PWD="$PWD"
cd "$(dirname "$0")/.." || exit 2
MODE=compare
if [ "${1:-}" = "--print" ]; then MODE=print; shift; fi
# abs PATH DEFAULT: PATH made absolute against the caller's folder, or DEFAULT (relative to the repository) if empty.
abs() {
  if [ -z "$1" ]; then printf '%s\n' "$2"; return; fi
  case "$1" in /*|[A-Za-z]:[\\/]*) printf '%s\n' "$1" ;; *) printf '%s\n' "$CALLER_PWD/$1" ;; esac
}
LOG_ARG="${1:-evidence/axioms.log}"
GOLDEN_ARG="${2:-tests/golden/statements.txt}"
LOG="$(abs "${1:-}" evidence/axioms.log)"
GOLDEN="$(abs "${2:-}" tests/golden/statements.txt)"

# The output of each Audit file follows its "== lake env lean Audit/... ==" header. The lines before its first axiom
# report (a line that starts with a single quote) are printed as they are; after it, report lines and the indented
# continuations of wrapped axiom lists are left out, and any other line is printed with the prefix AFTER-REPORT.
# Everything outside these sections is left out.
extract() {
  tr -d '\r' < "$1" | awk -v q="'" '
    /^== lake env lean Audit\// { insec = 1; inrep = 0; print; next }
    /^== / || /^exit=/ || /^end / { insec = 0; next }
    insec && index($0, q) == 1 { inrep = 1; next }
    insec && !inrep { print; next }
    insec && inrep && $0 !~ /^[ \t]/ { print "AFTER-REPORT " $0 }
  '
}

if [ ! -f "$LOG" ]; then
  echo "FAIL  $LOG_ARG does not exist (run just axioms first)"
  echo "STATEMENTS: FAIL"
  exit 1
fi
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
extract "$LOG" > "$TMP/actual"
if [ "$MODE" = print ]; then cat "$TMP/actual"; exit 0; fi

lines="$(grep -c '' "$TMP/actual")"
starts="$(grep -c '^[^ =]' "$TMP/actual")"   # lines in column 0 that are not headers
if [ "$starts" -eq 0 ]; then
  echo "FAIL  no #check output found in $LOG_ARG"
  echo "STATEMENTS: FAIL"
  exit 1
fi
if [ ! -f "$GOLDEN" ]; then
  echo "FAIL  $GOLDEN_ARG does not exist"
  echo "STATEMENTS: FAIL"
  exit 1
fi
# The number of #check and #print commands (other than #print axioms) in the Audit files the log names.
cmds=0
while IFS= read -r f; do
  [ -f "lean/$f" ] && cmds=$((cmds + $(tr -d '\r' < "lean/$f" | grep -cE '^#check |^#print ' ) - $(tr -d '\r' < "lean/$f" | grep -c '^#print axioms ')))
done < <(grep -o '^== lake env lean Audit/[A-Za-z0-9_]*\.lean' "$TMP/actual" | sed 's/^== lake env lean //' | LC_ALL=C sort -u)
echo "sha256 $GOLDEN_ARG: $(sha256sum "$GOLDEN" | cut -d' ' -f1)"
if cmp -s "$TMP/actual" "$GOLDEN"; then
  echo "STATEMENTS: PASS ($lines lines from $cmds #check and #print commands, identical to $GOLDEN_ARG)"
  exit 0
fi
echo "FAIL  the statements in $LOG_ARG differ from $GOLDEN_ARG (lines marked < are the golden ones):"
diff "$GOLDEN" "$TMP/actual" | head -40
echo "STATEMENTS: FAIL"
exit 1
