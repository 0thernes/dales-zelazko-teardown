#!/usr/bin/env bash
# Regression test for `scripts/dev.sh build` and `scripts/dev.sh axioms` (CHANGELOG, Fixed, 2026-12-09). Both must ask
# Lake for one target at a time, in dependency order, so that Lake starts one Lean process at a time. A plain
# `lake build`, or one `lake build DZTeardown`, lets Lake compile independent modules in parallel, and two Lean
# processes that import Mathlib can exhaust memory (AGENTS.md, known traps; docs/run-log.md).
# A fake `lake` in a temporary folder records the calls: nothing is built, no Lean process starts, and
# evidence/axioms.log is not touched (the axiom log goes to AXIOMS_LOG in the temporary folder).
# Usage: bash tests/test_dev_lake_order.sh      Exit status: 0 when both call sequences match, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || exit 2
grep -q 'AXIOMS_LOG' scripts/dev.sh || { echo "FAIL  scripts/dev.sh does not honour AXIOMS_LOG; not running, to protect evidence/axioms.log"; exit 1; }
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
FAILS=0

cat > "$TMP/lake" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CALLS"
exit 0
EOF
chmod +x "$TMP/lake"

targets="build OMAStatements
build Upstream
build DZTeardown.Dichotomy
build DZTeardown.Corollaries
build DZTeardown.Counterexample
build DZTeardown.CounterexampleExtras
build DZTeardown"

# check NAME EXPECTED ACTION: run scripts/dev.sh ACTION with the fake lake first on PATH and compare the Lake calls.
check() {
  local got
  : > "$TMP/calls-$1.txt"
  CALLS="$TMP/calls-$1.txt" PATH="$TMP:$PATH" AXIOMS_LOG="$TMP/axioms.log" bash scripts/dev.sh "$3" > "$TMP/out-$1.txt" 2>&1
  got="$(tr -d '\r' < "$TMP/calls-$1.txt")"
  if [ "$got" = "$2" ]; then
    echo "ok    dev.sh $3: one lake call per target, in dependency order"
  else
    echo "FAIL  dev.sh $3: the Lake calls differ from the expected sequence"
    echo "--- expected"; printf '%s\n' "$2"
    echo "--- got"; printf '%s\n' "${got:-(no calls)}"
    FAILS=$((FAILS + 1))
  fi
}

check build "$targets" build
check axioms "$targets
env lean Audit/Axioms.lean
env lean Audit/AxiomsExtras.lean" axioms

if [ "$FAILS" -eq 0 ]; then echo "test_dev_lake_order: PASS (2 of 2 cases)"; exit 0; fi
echo "test_dev_lake_order: FAIL ($FAILS of 2 cases)"
exit 1
