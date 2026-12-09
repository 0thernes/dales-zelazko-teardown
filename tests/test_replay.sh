#!/usr/bin/env bash
# Tests of scripts/replay.sh with fake `lean` and `lake` programs: nothing is built, no Lean process starts, and the
# repository's evidence/replay.log is not touched (each case runs in a temporary copy of the files the script reads).
#   1. Regression test (CHANGELOG, Fixed, 2026-12-09): step 2 asks Lake for one library at a time, then steps 3 and 4
#      run. One `lake build OMAStatements Upstream` call compiled two modules at once (docs/run-log.md).
#   2. Negative test: a changed upstream Lean file stops the script with exit status 1 before any build.
#   3. Negative test: an upstream file with no entry in evidence/upstream.sha256 stops it the same way.
#   4. A failed build ends the run with exit status 1, before the guards and leanchecker run.
#   5. Negative test: a missing evidence/upstream.sha256 stops it with exit status 1 before any build.
#   6. Negative test: a missing prebuilt Mathlib stops it with exit status 1 before any build (Lake would otherwise
#      compile Mathlib with many Lean processes at once).
# Usage: bash tests/test_replay.sh [SCRIPT]    SCRIPT defaults to scripts/replay.sh; give a modified copy to check
#        that these tests notice the change (scripts/mutation-tests.sh does). Exit status: 0 when every case behaves
#        as expected, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || exit 2
SCRIPT="${1:-scripts/replay.sh}"
[ -f "$SCRIPT" ] || { echo "test_replay: no such file: $SCRIPT"; exit 2; }
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
FAILS=0

mkdir -p "$TMP/bin"
cat > "$TMP/bin/lake" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CALLS"
[ "${1:-}" = "--version" ] && echo "Lake version (fake, for tests/test_replay.sh)"
if [ -n "${FAIL_ON:-}" ] && [ "$*" = "$FAIL_ON" ]; then echo "fake lake: failing on purpose: $*"; exit 1; fi
exit 0
EOF
cat > "$TMP/bin/lean" <<'EOF'
#!/usr/bin/env bash
printf 'lean %s\n' "$*" >> "$CALLS"
echo "Lean (fake, for tests/test_replay.sh)"
exit 0
EOF
chmod +x "$TMP/bin/lake" "$TMP/bin/lean"

# copy_of DIR: the files scripts/replay.sh reads, copied byte for byte into DIR.
copy_of() {
  mkdir -p "$1/scripts" "$1/evidence" "$1/lean/Upstream" "$1/lean/OMAStatements" || exit 2
  cp "$SCRIPT" "$1/scripts/replay.sh" &&
  cp evidence/upstream.sha256 "$1/evidence/" &&
  cp lean/lean-toolchain lean/lake-manifest.json "$1/lean/" &&
  cp lean/Upstream/DalesZelazkoDisproof.lean "$1/lean/Upstream/" &&
  cp lean/OMAStatements/S_dales_zelazko_conjecture.lean "$1/lean/OMAStatements/" || exit 2
  # An empty stand-in for the prebuilt Mathlib, whose presence replay.sh checks before the builds.
  mkdir -p "$1/lean/.lake/packages/mathlib/.lake/build/lib/lean" &&
  : > "$1/lean/.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean" || exit 2
}

# replay DIR [CALL]: run the copied script with the fakes first on PATH; the fake lake exits 1 on the Lake call CALL.
# Sets RC; the Lake calls go to DIR/calls.txt.
replay() {
  : > "$1/calls.txt"
  FAIL_ON="${2:-}" CALLS="$1/calls.txt" PATH="$TMP/bin:$PATH" bash "$1/scripts/replay.sh" > "$1/out.txt" 2>&1
  RC=$?
}

# The build and env calls only (the version queries are left out).
work_calls() { grep -E '^(build|env) ' "$1/calls.txt" | tr -d '\r'; }

ok() { echo "ok    $*"; }
bad() { echo "FAIL  $*"; FAILS=$((FAILS + 1)); }

# ---------- case 1: the order of the Lake calls ----------
D="$TMP/case1"; copy_of "$D"; replay "$D"
expected="build OMAStatements
build Upstream
env lean Audit/Replay.lean
env leanchecker Upstream.DalesZelazkoDisproof"
got="$(work_calls "$D")"
if [ "$RC" -eq 0 ] && [ "$got" = "$expected" ]; then
  ok "case 1: one library per lake build call, then the guards and leanchecker (exit 0)"
else
  bad "case 1: exit $RC; Lake calls differ from the expected order"
  echo "--- expected"; printf '%s\n' "$expected"
  echo "--- got"; printf '%s\n' "${got:-(none)}"
fi

# ---------- case 2: a changed upstream proof file ----------
D="$TMP/case2"; copy_of "$D"
printf '\n-- changed by tests/test_replay.sh\n' >> "$D/lean/Upstream/DalesZelazkoDisproof.lean"
replay "$D"
got="$(work_calls "$D")"
if [ "$RC" -eq 1 ] && [ -z "$got" ] && grep -q 'HASH MISMATCH: lean/Upstream/DalesZelazkoDisproof.lean' "$D/out.txt" \
   && grep -q 'Stopping before any build' "$D/out.txt"; then
  ok "case 2: a changed proof file is rejected before any build (exit 1, HASH MISMATCH)"
else
  bad "case 2: exit $RC; expected exit 1, a HASH MISMATCH line and no Lake build or env call"
  echo "--- Lake calls"; printf '%s\n' "${got:-(none)}"
  echo "--- last lines of output"; tail -n 8 "$D/out.txt"
fi

# ---------- case 3: no recorded hash for the statement file ----------
D="$TMP/case3"; copy_of "$D"
grep -v 'S_dales_zelazko_conjecture\.lean' "$D/evidence/upstream.sha256" > "$D/evidence/upstream.sha256.new" &&
  mv "$D/evidence/upstream.sha256.new" "$D/evidence/upstream.sha256"
replay "$D"
got="$(work_calls "$D")"
if [ "$RC" -eq 1 ] && [ -z "$got" ] \
   && grep -q 'HASH FAIL: evidence/upstream.sha256 has no entry for lean/OMAStatements/S_dales_zelazko_conjecture.lean' "$D/out.txt"; then
  ok "case 3: a file with no recorded hash is rejected before any build (exit 1, HASH FAIL)"
else
  bad "case 3: exit $RC; expected exit 1, a HASH FAIL line and no Lake build or env call"
  echo "--- Lake calls"; printf '%s\n' "${got:-(none)}"
  echo "--- last lines of output"; tail -n 8 "$D/out.txt"
fi

# ---------- case 4: a failed build ----------
D="$TMP/case4"; copy_of "$D"; replay "$D" "build Upstream"
got="$(work_calls "$D")"
expected="build OMAStatements
build Upstream"
if [ "$RC" -eq 1 ] && [ "$got" = "$expected" ] && grep -q '^RESULT: FAIL (step 2b: build the proof exited 1)' "$D/out.txt"; then
  ok "case 4: a failed build ends the run before the guards and leanchecker (exit 1, RESULT: FAIL)"
else
  bad "case 4: exit $RC; expected exit 1, RESULT: FAIL and no Lake call after the failed build"
  echo "--- Lake calls"; printf '%s\n' "${got:-(none)}"
  echo "--- last lines of output"; tail -n 8 "$D/out.txt"
fi

# ---------- case 5: the hash list is missing ----------
D="$TMP/case5"; copy_of "$D"; rm -f "$D/evidence/upstream.sha256"; replay "$D"
got="$(work_calls "$D")"
if [ "$RC" -eq 1 ] && [ -z "$got" ] && grep -q 'HASH FAIL: evidence/upstream.sha256 is missing' "$D/out.txt"; then
  ok "case 5: a missing hash list stops the run before any build (exit 1, HASH FAIL)"
else
  bad "case 5: exit $RC; expected exit 1, a HASH FAIL line and no Lake build or env call"
  echo "--- Lake calls"; printf '%s\n' "${got:-(none)}"
  echo "--- last lines of output"; tail -n 8 "$D/out.txt"
fi

# ---------- case 6: the prebuilt Mathlib is missing ----------
D="$TMP/case6"; copy_of "$D"; rm -f "$D/lean/.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean"; replay "$D"
got="$(work_calls "$D")"
if [ "$RC" -eq 1 ] && [ -z "$got" ] && grep -q 'the prebuilt Mathlib is missing' "$D/out.txt"; then
  ok "case 6: a missing prebuilt Mathlib stops the run before any build (exit 1)"
else
  bad "case 6: exit $RC; expected exit 1, the missing-Mathlib message and no Lake build or env call"
  echo "--- Lake calls"; printf '%s\n' "${got:-(none)}"
  echo "--- last lines of output"; tail -n 8 "$D/out.txt"
fi

if [ "$FAILS" -eq 0 ]; then echo "test_replay: PASS (6 of 6 cases)"; exit 0; fi
echo "test_replay: FAIL ($FAILS of 6 cases)"
exit 1
