#!/usr/bin/env bash
# Kernel replay of the upstream disproof (pull request lefttosolve2/open-math-agents#227766).
# Usage: bash scripts/replay.sh        (from any directory; paths are resolved from the repository root)
#
# Writes everything to evidence/replay.log (overwritten on each run) and exits non-zero if any step fails.
# The steps run strictly one after another: never run two Lean processes that import Mathlib at the same
# time (each committed about 7.6 GB of memory on Windows on 2026-12-09; see AGENTS.md, known traps).
# Step 2 asks Lake for one library at a time. Each library's modules form a chain, so Lake starts one Lean process
# at a time; `lake build OMAStatements Upstream` in one call compiled two modules at once (docs/run-log.md).
#   0. UTC start time; `lean --version` and `lake --version`, run inside lean/ so that elan uses lean/lean-toolchain
#   1. SHA-256 of the two verbatim upstream Lean files against their entries in evidence/upstream.sha256;
#      then a check that the prebuilt Mathlib is present (without it Lake would compile Mathlib, many modules at once)
#   2. lake build OMAStatements, then lake build Upstream    (inside lean/)
#   3. lake env lean Audit/Replay.lean                       (three guards, then #print axioms)
#   4. lake env leanchecker Upstream.DalesZelazkoDisproof    (replays the compiled module through the kernel)
# tests/test_replay.sh checks this order, and that a changed upstream file, a missing hash list or a missing prebuilt
# Mathlib stops the script before any build.
# Afterwards, scripts/check_axioms.sh checks the axiom reports in the log.
# This script never runs the upstream shell scripts (upstream/pr/tools_check.sh).
set -u

cd "$(dirname "$0")/.." || { echo "replay: cannot enter the repository root" >&2; exit 2; }

LOG="evidence/replay.log"
HASHES="evidence/upstream.sha256"
UPSTREAM_FILES=(
  "lean/Upstream/DalesZelazkoDisproof.lean"
  "lean/OMAStatements/S_dales_zelazko_conjecture.lean"
)
FAILED=()

MATHLIB_OLEAN="${MATHLIB_OLEAN:-lean/.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean}"
# The files whose uncommitted changes the log reports. They are read before the log is emptied: the log is itself a
# tracked file, so a test of the whole tree after that point would always find a change.
CODE_PATHS=(scripts lean tests experiments requirements.txt justfile)
code_state=""
if command -v git >/dev/null 2>&1 && git rev-parse --verify -q HEAD >/dev/null 2>&1; then
  changed="$(git diff --name-only HEAD -- "${CODE_PATHS[@]}" 2>/dev/null | tr '\n' ' ')"
  if [ -n "$changed" ]; then code_state=" (uncommitted changes in: ${changed% })"
  else code_state=" (no uncommitted changes in ${CODE_PATHS[*]})"; fi
fi

mkdir -p evidence || exit 2
: > "$LOG" || { echo "replay: cannot write $LOG" >&2; exit 2; }

utc() { date -u +%Y-%m-%dT%H:%M:%SZ; }
log() { printf '%s\n' "$*" | tee -a "$LOG"; }
loud() { printf '%s\n' "$*" | tee -a "$LOG" >&2; }

finish() {
  log ""
  log "end $(utc)"
  if [ ${#FAILED[@]} -eq 0 ]; then
    log "RESULT: PASS (every step exited 0; now run scripts/check_axioms.sh on $LOG)"
    exit 0
  fi
  loud "RESULT: FAIL (${FAILED[*]})"
  exit 1
}

# step TITLE CMD...: run CMD inside lean/, copy its output to the terminal and to the log,
# and record its exit code and duration. Returns the exit code of CMD.
step() {
  local title="$1"; shift
  local t0=$SECONDS rc
  log ""
  log "== $title: (cd lean && $*) =="
  ( cd lean && "$@" ) 2>&1 | tee -a "$LOG"
  rc=${PIPESTATUS[0]}
  log "$title: exit=$rc seconds=$((SECONDS - t0))"
  [ "$rc" -eq 0 ] || FAILED+=("$title exited $rc")
  return "$rc"
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  fi
}

# evidence/upstream.sha256 holds sha256sum lines: "<hash> *<path>" (binary mode) or "<hash>  <path>".
expected_hash() {
  awk -v want="$1" '{ sub(/\r$/, ""); h = $1; p = $0; sub(/^[0-9A-Fa-f]+ [ *]/, "", p); if (p == want) { print h; exit } }' "$HASHES"
}

other_lean_running() {
  if command -v pgrep >/dev/null 2>&1; then
    pgrep -x lean >/dev/null 2>&1
  elif command -v tasklist.exe >/dev/null 2>&1; then
    # No filter argument: `//FI` depends on MSYS path conversion, which users can switch off.
    tasklist.exe 2>/dev/null | grep -qi '^lean\.exe '
  else
    return 1
  fi
}

# ---------- step 0: start time, machine, pins and versions ----------
log "dales-zelazko-teardown: kernel replay of the upstream disproof"
log "start $(utc)"
log "host $(uname -srm 2>/dev/null || echo unknown)"
if command -v git >/dev/null 2>&1 && git rev-parse --verify -q HEAD >/dev/null 2>&1; then
  log "commit $(git rev-parse HEAD)$code_state"
else
  log "commit unknown (not a git checkout, or no commit yet)"
fi
log "lean/lean-toolchain: $(cat lean/lean-toolchain 2>/dev/null || echo missing)"
log "sha256 lean/lake-manifest.json: $(sha256_of lean/lake-manifest.json)"
log "sha256 scripts/replay.sh: $(sha256_of scripts/replay.sh)"
log "sha256 lean/Audit/Replay.lean (the guards): $(if [ -f lean/Audit/Replay.lean ]; then sha256_of lean/Audit/Replay.lean; else echo missing; fi)"
for f in lean/lakefile.toml lean/OMAStatements.lean lean/Upstream.lean; do
  log "sha256 $f: $(if [ -f "$f" ]; then sha256_of "$f"; else echo missing; fi)"
done

if other_lean_running; then
  loud "WARNING: another lean process is already running. Two Lean processes that import Mathlib can exhaust"
  loud "memory (see AGENTS.md, known traps). This run continues; if memory runs out, wait for the other process to"
  loud "finish and run this script again. Lean processes inside WSL2 are not visible from Windows, nor the reverse."
fi

log ""
log "== versions (inside lean/, so that elan uses lean/lean-toolchain) =="
if ! command -v lean >/dev/null 2>&1 || ! command -v lake >/dev/null 2>&1; then
  loud "replay: lean or lake is not on PATH. Install elan (https://github.com/leanprover/elan), then run: just setup"
  FAILED+=("toolchain not found")
  finish
fi
( cd lean && lean --version ) 2>&1 | tee -a "$LOG"; rc_lean=${PIPESTATUS[0]}
( cd lean && lake --version ) 2>&1 | tee -a "$LOG"; rc_lake=${PIPESTATUS[0]}
if [ "$rc_lean" -ne 0 ] || [ "$rc_lake" -ne 0 ]; then
  loud "replay: lean --version exited $rc_lean, lake --version exited $rc_lake"
  FAILED+=("version query")
  finish
fi

# ---------- step 1: the verbatim upstream files must match their recorded hashes ----------
log ""
log "== step 1: SHA-256 of the verbatim upstream Lean files against $HASHES =="
if [ ! -f "$HASHES" ]; then
  loud "HASH FAIL: $HASHES is missing"
  FAILED+=("hash check")
  finish
fi
hash_ok=1
for f in "${UPSTREAM_FILES[@]}"; do
  want="$(expected_hash "$f")"
  if [ -z "$want" ]; then loud "HASH FAIL: $HASHES has no entry for $f"; hash_ok=0; continue; fi
  if [ ! -f "$f" ]; then loud "HASH FAIL: $f is missing"; hash_ok=0; continue; fi
  got="$(sha256_of "$f")"
  if [ -z "$got" ]; then loud "HASH FAIL: neither sha256sum nor shasum is available"; hash_ok=0; continue; fi
  if [ "$got" = "$want" ]; then
    log "hash ok   $got  $f"
  else
    loud "HASH MISMATCH: $f"
    loud "  expected $want (from $HASHES)"
    loud "  actual   $got"
    hash_ok=0
  fi
done
if [ "$hash_ok" -ne 1 ]; then
  loud "replay: an upstream file does not match its recorded hash. The upstream files are verbatim and must"
  loud "never be edited. Stopping before any build."
  FAILED+=("hash check")
  finish
fi

# The prebuilt Mathlib must be present: without it, `lake build` would compile Mathlib, and Lake compiles independent
# modules in parallel, that is many Lean processes at once (AGENTS.md, known traps).
if [ ! -f "$MATHLIB_OLEAN" ]; then
  loud "replay: the prebuilt Mathlib is missing ($MATHLIB_OLEAN). Run: bash scripts/dev.sh setup lean"
  loud "Without it Lake would compile Mathlib with many Lean processes at once. Stopping before any build."
  FAILED+=("prebuilt Mathlib missing")
  finish
fi
log "prebuilt Mathlib present: $MATHLIB_OLEAN"

# ---------- steps 2 to 4: build, guards with axiom reports, kernel re-check ----------
# Steps 3 and 4 need the compiled modules, so a failed build ends the run.
step "step 2a: build the statement" lake build OMAStatements || finish
step "step 2b: build the proof" lake build Upstream || finish
step "step 3: guards and axiom reports" lake env lean Audit/Replay.lean
step "step 4: leanchecker" lake env leanchecker Upstream.DalesZelazkoDisproof
finish
