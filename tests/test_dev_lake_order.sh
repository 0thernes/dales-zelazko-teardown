#!/usr/bin/env bash
# Regression test for `scripts/dev.sh build` and `scripts/dev.sh axioms` (CHANGELOG, Fixed, 2026-12-09). Both must ask
# Lake for one target at a time, in dependency order, so that Lake starts one Lean process at a time. A plain
# `lake build`, or one `lake build DZTeardown`, lets Lake compile independent modules in parallel, and two Lean
# processes that import Mathlib can exhaust memory (AGENTS.md, known traps; docs/run-log.md). `axioms` then runs the
# two Audit files and leanchecker on each of our modules, one at a time. A third case checks that `build` makes no
# Lake call at all when the prebuilt Mathlib is missing (Lake would then compile Mathlib, many modules at once).
# A fake `lake` in a temporary folder records the calls: nothing is built and no Lean process starts. The axiom log
# goes to AXIOMS_LOG in the temporary folder, and the test fails if evidence/axioms.log changed while it ran.
# Usage: bash tests/test_dev_lake_order.sh      Exit status: 0 when all three cases behave as expected, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || exit 2
# dev.sh must take the log path from AXIOMS_LOG, or this test would overwrite the committed log.
grep -qF '${AXIOMS_LOG:-' scripts/dev.sh || { echo "FAIL  scripts/dev.sh does not honour AXIOMS_LOG; not running, to protect evidence/axioms.log"; exit 1; }
hash_of() { if [ -f "$1" ]; then sha256sum "$1" | cut -d' ' -f1; else echo none; fi; }
before="$(hash_of evidence/axioms.log)"
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
FAILS=0
: > "$TMP/Mathlib.olean"   # stand-in for the prebuilt Mathlib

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

# calls NAME ACTION OLEAN: run scripts/dev.sh ACTION with the fake lake first on PATH; the calls go to calls-NAME.txt.
calls() {
  : > "$TMP/calls-$1.txt"
  CALLS="$TMP/calls-$1.txt" PATH="$TMP:$PATH" AXIOMS_LOG="$TMP/axioms.log" MATHLIB_OLEAN="$3" \
    bash scripts/dev.sh "$2" > "$TMP/out-$1.txt" 2>&1
  RC=$?
  GOT="$(tr -d '\r' < "$TMP/calls-$1.txt")"
}

# check NAME EXPECTED ACTION: the Lake calls of dev.sh ACTION must equal EXPECTED.
check() {
  calls "$1" "$3" "$TMP/Mathlib.olean"
  if [ "$GOT" = "$2" ]; then
    echo "ok    dev.sh $3: one lake call per target, in dependency order"
  else
    echo "FAIL  dev.sh $3: the Lake calls differ from the expected sequence"
    echo "--- expected"; printf '%s\n' "$2"
    echo "--- got"; printf '%s\n' "${GOT:-(no calls)}"
    FAILS=$((FAILS + 1))
  fi
}

check build "$targets" build
check axioms "$targets
env lean Audit/Axioms.lean
env lean Audit/AxiomsExtras.lean
env leanchecker DZTeardown.Dichotomy
env leanchecker DZTeardown.Corollaries
env leanchecker DZTeardown.Counterexample
env leanchecker DZTeardown.CounterexampleExtras" axioms

calls missing build "$TMP/no-such-Mathlib.olean"
if [ "$RC" -ne 0 ] && [ -z "$GOT" ] && grep -q 'the prebuilt Mathlib is missing' "$TMP/out-missing.txt"; then
  echo "ok    dev.sh build without the prebuilt Mathlib: no lake call, exit $RC"
else
  echo "FAIL  dev.sh build without the prebuilt Mathlib: exit $RC, lake calls: ${GOT:-(none)}"
  tail -n 3 "$TMP/out-missing.txt"
  FAILS=$((FAILS + 1))
fi

after="$(hash_of evidence/axioms.log)"
if [ "$before" != "$after" ]; then
  echo "FAIL  evidence/axioms.log changed while this test ran (sha256 $before, now $after)"
  FAILS=$((FAILS + 1))
fi

if [ "$FAILS" -eq 0 ]; then echo "test_dev_lake_order: PASS (3 of 3 cases; evidence/axioms.log unchanged)"; exit 0; fi
echo "test_dev_lake_order: FAIL ($FAILS problems)"
exit 1
