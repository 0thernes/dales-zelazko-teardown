#!/usr/bin/env bash
# Mutation tests (Build Standard B05 and B13). Each mutant breaks one safeguard of the scripts, or one claim or one
# function of the Python tests, in a temporary copy of the files involved, then runs the test that should catch it.
# A mutant is caught when that test fails. Each test first runs on an unchanged copy (a baseline), where it must pass.
# A mutant whose pattern no longer matches its file is reported as NOT APPLIED and fails the run, so a stale mutant
# cannot pass silently. Nothing in the repository is changed, and no Lean process starts: the script tests use fake
# lean and lake programs. The Lean theorems themselves are covered differently: the kernel checks them, and
# scripts/negative-tests.sh shows that the axiom check rejects a proof that uses sorry or an extra axiom.
# Output: evidence/mutation-tests.log. Usage: bash scripts/mutation-tests.sh
# Exit status: 0 when every baseline passes and every mutant is applied and caught, 1 otherwise.
set -u
cd "$(dirname "$0")/.." || { echo "mutation-tests: cannot enter the repository root" >&2; exit 2; }
LOG="evidence/mutation-tests.log"
TMP="$(mktemp -d)" || exit 2
trap 'rm -rf "$TMP"' EXIT
mkdir -p evidence
: > "$LOG" || exit 2
say() { printf '%s\n' "$*" | tee -a "$LOG"; }

# Everything the tests read, copied with relative paths (no absolute path reaches the log).
FILES=(scripts/replay.sh scripts/check_axioms.sh scripts/check_statements.sh scripts/negative-tests.sh scripts/dev.sh
       tests experiments evidence/axioms.log
       requirements.txt evidence/upstream.sha256 lean/lean-toolchain lean/lake-manifest.json
       lean/Upstream/DalesZelazkoDisproof.lean lean/OMAStatements/S_dales_zelazko_conjecture.lean
       lean/DZTeardown.lean lean/DZTeardown lean/Audit)

PY="${PYTHON:-}"
[ -n "$PY" ] || PY="$(bash scripts/dev.sh python-info 2>/dev/null | sed -n 's/^python=\([^ ]*\) .*/\1/p')"

say "mutation tests, run $(date -u +%Y-%m-%dT%H:%M:%SZ)"
say "python: ${PY:-none found} $( [ -n "$PY" ] && "$PY" -c 'import sys, numpy; print(sys.version.split()[0], "numpy", numpy.__version__)' 2>/dev/null | tr -d '\r')"
say "sha256 scripts/mutation-tests.sh (this set of mutants): $(sha256sum scripts/mutation-tests.sh | cut -d' ' -f1)"
say "sha256 of the files that the mutants change (unchanged originals):"
sha256sum scripts/replay.sh scripts/check_axioms.sh scripts/check_statements.sh scripts/dev.sh experiments/test_graded_models.py \
  experiments/graded_models.py | tee -a "$LOG"
say ""

# fresh_copy NAME: a new copy of FILES in $TMP/NAME.
fresh_copy() {
  mkdir -p "$TMP/$1" && tar cf - --exclude=__pycache__ "${FILES[@]}" | (cd "$TMP/$1" && tar xf -) \
    || { echo "mutation-tests: cannot copy the files" >&2; exit 2; }
}

# mutate DIR FILE SED-EXPRESSION: apply the expression (extended regular expressions) to DIR/FILE. Returns 1 if the
# file did not change.
mutate() {
  local f="$1/$2"
  cp "$f" "$f.orig" && sed -E "$3" "$f.orig" > "$f" || return 1
  if cmp -s "$f" "$f.orig"; then rm -f "$f.orig"; return 1; fi
  rm -f "$f.orig"
}

# The tests. Each takes the directory of a copy (and, for Python, the test function) and runs inside that copy.
t_replay()       { ( cd "$1" && bash tests/test_replay.sh ); }
t_negative()     { ( cd "$1" && bash scripts/negative-tests.sh ); }
t_python_choice(){ ( cd "$1" && bash tests/test_dev_python.sh ); }
t_lake_order()   { ( cd "$1" && bash tests/test_dev_lake_order.sh ); }
t_determinism()  { ( cd "$1" && PYTHON="$PY" bash tests/test_determinism.sh ); }
t_statements()   { ( cd "$1" && bash tests/test_statements.sh ); }
t_cli()          { ( cd "$1" && bash tests/test_dev_cli.sh ); }
t_py() {
  [ -n "$PY" ] || { echo "no Python 3 found"; return 3; }
  ( cd "$1" && "$PY" -I -c "import sys; sys.path.insert(0, 'experiments'); import test_graded_models as t; t.$2()" )
}
label() {
  case "$1" in
    t_replay) echo "tests/test_replay.sh" ;;
    t_negative) echo "scripts/negative-tests.sh" ;;
    t_python_choice) echo "tests/test_dev_python.sh" ;;
    t_lake_order) echo "tests/test_dev_lake_order.sh" ;;
    t_determinism) echo "tests/test_determinism.sh" ;;
    t_statements) echo "tests/test_statements.sh" ;;
    t_cli) echo "tests/test_dev_cli.sh" ;;
    t_py) echo "experiments/test_graded_models.py::$2" ;;
  esac
}

BASE=0; CAUGHT=0; MUTANTS=0; PROBLEMS=0

baseline() {  # TEST [ARG]
  local name="base-$1-${2:-}" rc
  BASE=$((BASE + 1)); fresh_copy "$name"
  "$1" "$TMP/$name" "${2:-}" > "$TMP/$name.out" 2>&1; rc=$?
  if [ "$rc" -eq 0 ]; then say "baseline ok   $(label "$1" "${2:-}") passes on the unchanged copy"
  else say "BASELINE FAIL $(label "$1" "${2:-}") (exit $rc) on the unchanged copy"; tail -n 6 "$TMP/$name.out" | tee -a "$LOG"
       PROBLEMS=$((PROBLEMS + 1)); fi
}

mutant() {  # ID FILE SED-EXPRESSION TEST ARG DESCRIPTION
  local id="$1" file="$2" expr="$3" test="$4" arg="$5" what="$6" rc
  MUTANTS=$((MUTANTS + 1)); fresh_copy "$id"
  if ! mutate "$TMP/$id" "$file" "$expr"; then
    say "NOT APPLIED   $id  $file: the pattern no longer matches ($what)"; PROBLEMS=$((PROBLEMS + 1)); return
  fi
  "$test" "$TMP/$id" "$arg" > "$TMP/$id.out" 2>&1; rc=$?
  if [ "$rc" -ne 0 ] && [ "$rc" -ne 3 ]; then
    say "caught        $id  $what: $(label "$test" "$arg") failed (exit $rc)"; CAUGHT=$((CAUGHT + 1))
  else
    say "SURVIVED      $id  $what: $(label "$test" "$arg") exited $rc"; PROBLEMS=$((PROBLEMS + 1))
  fi
}

say "== baselines"
baseline t_replay
baseline t_negative
baseline t_python_choice
baseline t_lake_order
baseline t_determinism
baseline t_statements
baseline t_cli
baseline t_py test_trace_identity_and_jsr_lower_bound
baseline t_py test_decomposition_constant_sqrt2
baseline t_py test_printed_corollary_argument_proves_too_much
baseline t_py test_exact_rational_trace_identity
baseline t_py test_zero_fiber_is_rejected
baseline t_py test_axiom_check_detects_a_broken_family

say ""
say "== mutants of the scripts' safeguards"
mutant S1 scripts/replay.sh \
  's/^step "step 2a: build the statement" lake build OMAStatements \|\| finish$/step "step 2: build" lake build OMAStatements Upstream || finish/; /^step "step 2b: build the proof"/d' \
  t_replay "" "replay.sh builds both libraries in one lake call (the defect fixed on 2026-12-09)"
mutant S2 scripts/replay.sh 's/if \[ "\$hash_ok" -ne 1 \]; then/if false; then/' \
  t_replay "" "replay.sh ignores a hash mismatch"
mutant S3 scripts/replay.sh 's/ \|\| finish$//' \
  t_replay "" "replay.sh runs the guards and leanchecker after a failed build"
mutant S4 scripts/check_axioms.sh 's/allowed\["Quot\.sound"\] = 1 \}/allowed["Quot.sound"] = 1; allowed["sorryAx"] = 1 }/' \
  t_negative "" "check_axioms.sh accepts sorryAx"
mutant S5 scripts/check_axioms.sh 's/if \(reports == 0\)/if (0)/' \
  t_negative "" "check_axioms.sh accepts a log without any axiom report"
mutant S6 scripts/check_axioms.sh 's/\(sorry\|admit\|native_decide\)/(admit|native_decide)/' \
  t_negative "" "check_axioms.sh no longer looks for sorry"
mutant S7 scripts/check_axioms.sh 's/\)\*axiom\(/)*axiomXYZ(/' \
  t_negative "" "check_axioms.sh no longer flags axiom declarations"
mutant S8 scripts/dev.sh 's/if \[ -n "\$want" \]; then/if false; then/' \
  t_python_choice "" "dev.sh picks the first Python 3 without checking for the pinned numpy (the defect fixed on 2026-12-09)"
mutant S9 scripts/dev.sh 's/^LEAN_TARGETS=\(.*\)$/LEAN_TARGETS=(OMAStatements Upstream DZTeardown)/' \
  t_lake_order "" "dev.sh asks Lake for whole libraries, so Lake compiles independent modules in parallel (the defect fixed on 2026-12-09)"
mutant S10 scripts/check_statements.sh 's/if cmp -s "\$TMP\/actual" "\$GOLDEN"; then/if true; then/' \
  t_statements "" "check_statements.sh accepts any statements, so a weakened theorem would pass"
mutant S11 scripts/dev.sh '/unknown stack/ s/; exit 2 ;;/ ;;/' \
  t_cli "" "dev.sh accepts an unknown setup stack and exits 0"

say ""
say "== mutants of the claims tested in Python (each makes the claim stronger than what is true)"
mutant P1 experiments/test_graded_models.py 's/assert ratio >= 1 - 1e-9/assert ratio >= 1.5/' \
  t_py test_trace_identity_and_jsr_lower_bound "Theorem 5.2 bound claimed 1.5 times larger"
mutant P2 experiments/test_graded_models.py 's/assert ratio <= math\.sqrt\(2\) \+ 1e-9, ratio/assert ratio <= 1.0 + 1e-9, ratio/' \
  t_py test_decomposition_constant_sqrt2 "Proposition 5.1 constant sqrt 2 replaced by 1"
mutant P3 experiments/test_graded_models.py 's/mu_half = 2\.0\*\*-k \* math/mu_half = 1.0 * math/' \
  t_py test_printed_corollary_argument_proves_too_much "the witness uses x_i instead of x_i/2, for which the hypothesis fails"
mutant P4 experiments/test_graded_models.py 's/max\(diag\) >= Fraction\(1, 2\*\*n\)/max(diag) >= Fraction(3, 2**n)/' \
  t_py test_exact_rational_trace_identity "exact bound claimed 3 times larger"

say ""
say "== mutants of the Python model code"
mutant P5 experiments/graded_models.py 's/^    return B @ B\.conj\(\)\.T$/    return 0.5 * (B @ B.conj().T)/' \
  t_py test_trace_identity_and_jsr_lower_bound "projector() returns half the projector"
mutant P6 experiments/graded_models.py 's/^    return diag$/    return [x \/ 2 for x in diag]/' \
  t_py test_exact_rational_trace_identity "rational_projector_diagonal() returns half the diagonal"

say ""
say "== mutants of the safeguards of the Python tests"
mutant P7 experiments/test_graded_models.py 's/^    return float\(np\.linalg\.norm\(gm\.projector\(small\) @ big - big\)\)$/    return 0.0/' \
  t_py test_axiom_check_detects_a_broken_family "the inclusion check of the axiom always reports 0"
mutant P8 experiments/test_graded_models.py 's/^(        )assert B\.shape\[1\] >= 1, /\1pass  # /' \
  t_py test_zero_fiber_is_rejected "fibers() accepts a zero fiber again (the silent skip fixed on 2026-12-09)"
mutant P9 experiments/test_graded_models.py 's/rng = np\.random\.default_rng\(13\)/rng = np.random.default_rng()/' \
  t_determinism "" "the control test draws without a seed, so two runs print different values"

say ""
say "end $(date -u +%Y-%m-%dT%H:%M:%SZ)"
if [ "$PROBLEMS" -eq 0 ]; then
  say "MUTATION TESTS: PASS ($BASE of $BASE baselines passed; $CAUGHT of $MUTANTS mutants caught)"
  exit 0
fi
say "MUTATION TESTS: FAIL ($PROBLEMS problems: a baseline failed, or a mutant survived or was not applied; $CAUGHT of $MUTANTS mutants caught)"
exit 1
