#!/usr/bin/env bash
# Developer commands for dales-zelazko-teardown (adapted from the Build Standard for LLMs v1.2.0 template).
# Usage: scripts/dev.sh <command> [argument]
#   detect | setup [lean|python|latex] | build | test | axioms | experiments | script-tests | mutation-tests
#   python-info | lint | bench | paper | reproduce | llms | clean | release X.Y.Z
# PYTHON chooses the Python interpreter (otherwise one that already has the pinned numpy is preferred); AXIOMS_LOG
# moves the log of `axioms` away from evidence/axioms.log; MATHLIB_OLEAN names the file whose presence shows that the
# prebuilt Mathlib is there (the tests point it at a stand-in). Stack: lean (lean/), python (experiments/), latex (paper/).
# Lean steps run strictly one at a time: never two Lean processes that import Mathlib at once (AGENTS.md, known traps).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

ACTION="${1:-help}"; shift || true
STATUS=0
PY=""

has() { command -v "$1" >/dev/null 2>&1; }
note() { printf '[dev] %s\n' "$*"; }
skip() { note "skip $1: $2"; }
utc() { date -u +%Y-%m-%dT%H:%M:%SZ; }
run() { note "\$ $*"; "$@" || { note "failed ($?): $*"; STATUS=1; }; }
in_lean() { note "\$ (cd lean && $*)"; ( cd lean && "$@" ) || { note "failed ($?): (cd lean && $*)"; STATUS=1; }; }

# The Lake targets of lean/, in dependency order. They are built with one `lake build` call per target: the modules
# of a target that are not yet built then form a chain, so Lake runs one Lean process at a time. A plain `lake build`,
# or one call with several targets, let Lake compile independent modules in parallel (docs/run-log.md, 2026-12-09), and
# two Lean processes that import Mathlib can exhaust memory. tests/test_dev_lake_order.sh checks the calls.
LEAN_TARGETS=(OMAStatements Upstream DZTeardown.Dichotomy DZTeardown.Corollaries DZTeardown.Counterexample DZTeardown.CounterexampleExtras DZTeardown)
# The modules of our own library that hold declarations; `just axioms` runs leanchecker on each, one at a time.
OUR_MODULES=(DZTeardown.Dichotomy DZTeardown.Corollaries DZTeardown.Counterexample DZTeardown.CounterexampleExtras)
MATHLIB_OLEAN="${MATHLIB_OLEAN:-lean/.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean}"

# The prebuilt Mathlib must be present before any build: without it, `lake build` would compile Mathlib, and Lake
# compiles independent modules in parallel, that is many Lean processes at once (AGENTS.md, known traps).
mathlib_ready() {
  [ -f "$MATHLIB_OLEAN" ] && return 0
  note "the prebuilt Mathlib is missing ($MATHLIB_OLEAN): run bash scripts/dev.sh setup lean first."
  note "Without it Lake would compile Mathlib with many Lean processes at once; nothing was built."
  STATUS=1
  return 1
}

# The numpy version pinned in requirements.txt (empty if none).
pinned_numpy() { sed -n 's/^numpy==\([^ ;#]*\).*/\1/p' requirements.txt 2>/dev/null | head -n 1; }
numpy_of() { "$1" -c 'import numpy; print(numpy.__version__)' 2>/dev/null | tr -d '\r'; }

# A working Python 3, chosen in this order: $PYTHON if set; else the first of python3, python that already has the
# pinned numpy; else the first of them that runs Python 3. On Windows python3 and python can be different
# installations (or python3 an app-store alias that does not run), so each candidate is tried. Choosing the first
# working one without the numpy check made setup try to build numpy from source into an unrelated interpreter.
pick_python() {
  local c want
  [ -n "$PY" ] && return 0
  if [ -n "${PYTHON:-}" ]; then PY="$PYTHON"; return 0; fi
  want="$(pinned_numpy)"
  if [ -n "$want" ]; then
    for c in python3 python; do
      if has "$c" && [ "$(numpy_of "$c")" = "$want" ]; then PY="$c"; return 0; fi
    done
  fi
  for c in python3 python; do
    if has "$c" && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1; then
      PY="$c"; return 0
    fi
  done
  return 1
}

python_info() {
  pick_python || { note "no working Python 3 found"; STATUS=1; return; }
  echo "python=$PY version=$("$PY" -c 'import sys; print(sys.version.split()[0])' 2>/dev/null | tr -d '\r') numpy=$(numpy_of "$PY") pinned=$(pinned_numpy)"
}

detect_one() {
  case "$1" in
    lean) [ -f lean/lakefile.toml ] ;;
    python) compgen -G 'experiments/test_*.py' >/dev/null 2>&1 ;;
    latex) [ -f paper/main.tex ] ;;
    *) return 1 ;;
  esac
}

# ---------- setup ----------
setup_lean() {
  if ! has elan && ! has lake; then
    note "elan not found: install it from https://github.com/leanprover/elan; it then installs the toolchain pinned in lean/lean-toolchain"
    STATUS=1
    return
  fi
  in_lean lake exe cache get
}
setup_python() {
  local want have
  pick_python || { skip python "no working Python 3 found"; return; }
  want="$(pinned_numpy)"
  have="$(numpy_of "$PY")"
  if [ -n "$want" ] && [ "$have" = "$want" ]; then
    note "$PY already has numpy $have, as pinned in requirements.txt: nothing to install"
    return
  fi
  [ -f requirements.txt ] || return
  note "\$ $PY -m pip install -r requirements.txt"
  "$PY" -m pip install -r requirements.txt && return
  note "failed: $PY -m pip install -r requirements.txt"
  note "If pip refuses because the Python is externally managed (PEP 668, Debian and Ubuntu), use a virtual environment:"
  note "  python3 -m venv .venv && .venv/bin/pip install -r requirements.txt   (Debian and Ubuntu need python3-venv)"
  note "  then run with PYTHON=.venv/bin/python, for example: PYTHON=.venv/bin/python bash scripts/dev.sh test"
  note "numpy 2.0.2 publishes wheels for Python 3.9 to 3.12 only; with a newer Python, pip tries to build it from source."
  STATUS=1
}
setup_latex() {
  if has tectonic; then note "tectonic found: $(tectonic --version 2>/dev/null | head -n 1)"
  else skip latex "tectonic not installed (needed only for: just paper)"; fi
}

# ---------- build and checks ----------
build_lean() {
  has lake || { note "lake not found: run just setup"; STATUS=1; return; }
  mathlib_ready || return
  local t
  for t in "${LEAN_TARGETS[@]}"; do
    note "\$ (cd lean && lake build $t)"
    ( cd lean && lake build "$t" ) || { note "failed ($?): (cd lean && lake build $t)"; STATUS=1; return; }
  done
}

# The Python numerical consistency checks; the output also goes to evidence/experiments.log.
experiments() {
  if ! compgen -G 'experiments/test_*.py' >/dev/null 2>&1; then skip python "no experiments/test_*.py"; return; fi
  pick_python || { note "no working Python 3 found"; STATUS=1; return; }
  local f rc log="evidence/experiments.log"
  note "$(python_info)"
  mkdir -p evidence
  {
    printf 'start %s\n' "$(utc)"
    printf 'python %s numpy %s\n' "$("$PY" -c 'import sys; print(sys.version.split()[0])' 2>/dev/null | tr -d '\r')" "$(numpy_of "$PY")"
    sha256sum experiments/*.py
  } 2>&1 | tee "$log"
  for f in experiments/test_*.py; do
    note "\$ $PY -I $f" | tee -a "$log"
    "$PY" -I "$f" 2>&1 | tee -a "$log"; rc=${PIPESTATUS[0]}
    printf 'exit=%s\n' "$rc" | tee -a "$log"
    [ "$rc" -eq 0 ] || { note "failed ($rc): $PY -I $f"; STATUS=1; }
  done
  printf 'end %s\n' "$(utc)" | tee -a "$log"
}

# Tests of the scripts themselves (tests/test_*.sh). They use fake lean, lake and python programs, so no Lean
# process starts. The output also goes to evidence/script-tests.log.
script_tests() {
  local t rc log="evidence/script-tests.log"
  mkdir -p evidence
  { printf 'start %s\n' "$(utc)"; sha256sum scripts/dev.sh scripts/replay.sh tests/test_*.sh; } 2>&1 | tee "$log"
  for t in tests/test_*.sh; do
    note "\$ bash $t" | tee -a "$log"
    bash "$t" 2>&1 | tee -a "$log"; rc=${PIPESTATUS[0]}
    [ "$rc" -eq 0 ] || { note "failed ($rc): bash $t" | tee -a "$log"; STATUS=1; }
  done
  printf 'end %s\n' "$(utc)" | tee -a "$log"
}

test_all() {
  run bash scripts/replay.sh
  run bash scripts/check_axioms.sh
  run bash scripts/negative-tests.sh
  script_tests
  run bash scripts/mutation-tests.sh
  experiments
}

# Our own theorems: build every Lake target one at a time, print the axioms of every reported declaration, then
# check them. The log goes to evidence/axioms.log, or to AXIOMS_LOG if that is set.
axioms() {
  has lake || { note "lake not found: run just setup"; STATUS=1; return; }
  mathlib_ready || return
  local log="${AXIOMS_LOG:-evidence/axioms.log}" rc
  mkdir -p "$(dirname "$log")"
  printf 'start %s\n' "$(utc)" | tee "$log"
  # The exact sources this log is about, and the Lake configuration that builds them.
  ( cd lean && sha256sum DZTeardown.lean DZTeardown/*.lean Audit/Axioms.lean Audit/AxiomsExtras.lean lakefile.toml \
      lake-manifest.json ) 2>&1 | tee -a "$log"
  # One target at a time, in dependency order (LEAN_TARGETS), so that Lake runs one Lean process at a time.
  note "\$ (cd lean && lake build each of ${LEAN_TARGETS[*]}; lake env lean Audit/Axioms.lean and Audit/AxiomsExtras.lean;
        lake env leanchecker on each of ${OUR_MODULES[*]})"
  (
    cd lean || exit 1
    for t in "${LEAN_TARGETS[@]}"; do
      echo "== lake build $t =="
      lake build "$t" || exit $?
    done
    echo "== lake env lean Audit/Axioms.lean =="
    lake env lean Audit/Axioms.lean || exit $?
    echo "== lake env lean Audit/AxiomsExtras.lean =="
    lake env lean Audit/AxiomsExtras.lean || exit $?
    # leanchecker replays the declarations of each of our modules through the kernel once more, one module at a time.
    for m in "${OUR_MODULES[@]}"; do
      echo "== lake env leanchecker $m =="
      t0=$SECONDS
      lake env leanchecker "$m" || exit $?
      echo "leanchecker $m: exit=0 seconds=$((SECONDS - t0))"
    done
  ) 2>&1 | tee -a "$log"
  rc=${PIPESTATUS[0]}
  printf 'exit=%s\nend %s\n' "$rc" "$(utc)" | tee -a "$log"
  [ "$rc" -eq 0 ] || { note "failed ($rc): build or axiom report of our own theorems"; STATUS=1; }
  run bash scripts/check_axioms.sh "$log"
  run bash scripts/check_statements.sh "$log"
}

lint() {
  # Report-only: findings are printed, never turned into a failing exit status.
  if has shellcheck; then note "\$ shellcheck scripts/*.sh"; shellcheck scripts/*.sh || note "shellcheck reported findings (report-only)"
  else skip lint "shellcheck not installed"; fi
  if has ruff; then note "\$ ruff check experiments scripts"; ruff check experiments scripts || note "ruff reported findings (report-only)"
  else skip lint "ruff not installed"; fi
  if has mypy; then note "\$ mypy experiments"; mypy experiments || note "mypy reported findings (report-only)"
  else skip lint "mypy not installed"; fi
  note "Lean: the core linters (for example unused variables) print warnings during lake build; read the build output."
}

bench() {
  note "no benchmarks apply: the project states no speed, memory or efficiency claim (repo.yaml: perf false, B26 n/a)."
  note "The durations in the logs and the memory, disk and time figures in README.md are observations of logged runs on"
  note "one machine, stated as resource needs, not benchmarks."
}

# The paper, built with tectonic into paper/build/; the output also goes to evidence/paper-build.log, with the
# SHA-256 of the sources it built and of the PDF.
paper() {
  has tectonic || { note "tectonic not installed: see https://tectonic-typesetting.github.io"; STATUS=1; return; }
  local log="evidence/paper-build.log" rc
  mkdir -p evidence
  { printf 'start %s\n' "$(utc)"; tectonic --version 2>&1 | head -n 1; sha256sum paper/*.tex; } 2>&1 | tee "$log"
  note "\$ (cd paper && tectonic --keep-logs --outdir build main.tex)" | tee -a "$log"
  ( cd paper && mkdir -p build && tectonic --keep-logs --outdir build main.tex ) 2>&1 | tee -a "$log"; rc=${PIPESTATUS[0]}
  { printf 'exit=%s\n' "$rc"; [ -f paper/build/main.pdf ] && sha256sum paper/build/main.pdf; printf 'end %s\n' "$(utc)"; } 2>&1 | tee -a "$log"
  [ "$rc" -eq 0 ] || { note "failed ($rc): paper build"; STATUS=1; }
}

reproduce() {
  note "reproduce: clean replay end to end; logs go to evidence/ (replay, negative-tests, script-tests, mutation-tests, experiments, axioms)"
  note "removing the compiled output of this workspace, lean/.lake/build (the Mathlib cache in lean/.lake/packages stays)"
  rm -rf lean/.lake/build
  setup_lean
  if [ "$STATUS" -ne 0 ]; then note "reproduce: setup failed; stopping"; return; fi
  setup_python
  test_all
  axioms
  if [ "$STATUS" -eq 0 ]; then note "reproduce: every step passed"; else note "reproduce: at least one step failed (see above)"; fi
}

# llms-full.txt = AGENTS.md, two blank lines, a rule of 78 dashes, a blank line, docs/build-standard.md.
llms() {
  if [ ! -f AGENTS.md ] || [ ! -f docs/build-standard.md ]; then note "AGENTS.md or docs/build-standard.md is missing"; STATUS=1; return; fi
  local rule
  rule="$(printf '%078d' 0 | tr 0 -)"
  { cat AGENTS.md; printf '\n\n%s\n\n' "$rule"; cat docs/build-standard.md; } > llms-full.txt
  note "llms-full.txt regenerated from AGENTS.md and docs/build-standard.md"
}

clean() { run rm -rf lean/.lake/build paper/build experiments/__pycache__ .pytest_cache .ruff_cache .mypy_cache; }

# ---------- release ----------
release() {
  local v="${1:-}" d f
  [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.-]+)?$ ]] || { note "usage: dev.sh release X.Y.Z"; exit 2; }
  if git rev-parse -q --verify "refs/tags/v$v" >/dev/null 2>&1; then note "tag v$v already exists"; exit 2; fi
  grep -Eq "^## \[$v\]" CHANGELOG.md || { note "CHANGELOG.md has no '## [$v]' section; move the Unreleased notes under '## [$v] - $(date +%F)' first"; exit 2; }
  if grep -E "^## \[$v\]" CHANGELOG.md | grep -q 'TODO'; then note "the CHANGELOG.md heading for $v still holds a TODO; write the release date (YYYY-MM-DD) first"; exit 2; fi
  d="$(date +%F)"
  printf '%s\n' "$v" > VERSION
  if [ -f CITATION.cff ]; then
    sed -i.bak -E "s/^version: .*/version: \"$v\"/" CITATION.cff && rm -f CITATION.cff.bak
    if grep -q '^date-released:' CITATION.cff; then
      sed -i.bak -E "s/^date-released: .*/date-released: \"$d\"/" CITATION.cff && rm -f CITATION.cff.bak
    else
      printf 'date-released: "%s"\n' "$d" >> CITATION.cff
    fi
  fi
  if [ -f codemeta.json ]; then sed -i.bak -E "s/^(  \"version\": )\"[^\"]*\"/\1\"$v\"/" codemeta.json && rm -f codemeta.json.bak; fi
  for f in VERSION CITATION.cff codemeta.json CHANGELOG.md; do [ -f "$f" ] && git add -- "$f"; done
  # Commit only when something changed, and stop on any failure: a failed commit must not lead to a tag on the
  # previous commit, and a failed push must not end with exit status 0.
  if ! git diff --cached --quiet; then
    git commit -m "Release v$v" || { note "commit failed: nothing was tagged or pushed"; exit 1; }
  fi
  git tag -a "v$v" -m "v$v" || { note "tag v$v failed: nothing was pushed"; exit 1; }   # plain annotated tag, never signed
  if git remote get-url origin >/dev/null 2>&1; then
    git push origin HEAD:main --follow-tags || { note "push failed: the commit and tag v$v exist only locally"; exit 1; }
  else
    note "no remote named origin: the commit and tag v$v exist only locally; nothing was pushed"
  fi
}

case "$ACTION" in
  detect) for s in lean python latex; do if detect_one "$s"; then echo "$s=true"; else echo "$s=false"; fi; done ;;
  setup)
    case "${1:-all}" in
      lean) setup_lean ;;
      python) setup_python ;;
      latex) setup_latex ;;
      all) setup_lean; setup_python; setup_latex ;;
      *) note "unknown stack '$1' (lean, python or latex)"; exit 2 ;;
    esac ;;
  build) build_lean ;;
  test) test_all ;;
  axioms) axioms ;;
  experiments) experiments ;;
  script-tests) script_tests ;;
  mutation-tests) run bash scripts/mutation-tests.sh ;;
  python-info) python_info ;;
  lint) lint ;;
  bench) bench ;;
  paper) paper ;;
  reproduce) reproduce ;;
  llms) llms ;;
  clean) clean ;;
  release) release "${1:-}" ;;
  help|-h|--help) sed -n '2,7p' "$0"; exit 0 ;;
  *) sed -n '2,7p' "$0" >&2; note "unknown command '$ACTION'"; exit 2 ;;
esac
exit "$STATUS"
