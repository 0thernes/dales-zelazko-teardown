# When two generators describe just one direction

OpenAI Codex reviewed and corrected the finite window model on 20 December
2026, starting from [commit e9fc38a](https://github.com/0thernes/dales-zelazko-teardown/tree/e9fc38a89971a399a15348b6858f1f695d6d7487).
This is an internal review. Independent replication and human review remain open.

## Findings

**Bug in numerical rank.** At width one list `(1, 0)` twice. Only the all-zero
word is allowed in positive degree. The old reduced QR basis completed the
dependent columns to an orthonormal pair, enlarging the allowed space.

| Degree | Previous dimension | Corrected dimension | Rational dimension |
| ---: | ---: | ---: | ---: |
| 1 | 2 | 1 | 1 |
| 2 | 4 | 1 | 1 |
| 3 | 8 | 1 | 1 |
| 4 | 16 | 1 | 1 |

A zero matrix with four rows and two columns returned dimension two at
width and degree two. The correct answer is zero. The new implementation
drops zero columns, scales each remaining column by its largest absolute
real or imaginary component and extracts the span by singular value
decomposition (SVD). Further regressions cover complex multiples, changes
of units, subnormal inputs and empty lists of generators.

**Error in exact arithmetic.** Ordinary division on the integer row `[3, -1]`
produced a binary approximation to one third. Converting entries to `Fraction`
before elimination gives exactly `(1/3, 1)`. Even a very close floating
approximation fails the regression.

The examples exercise the finite calculations behind [C8–C10](../../CLAIMS.md).
The previous tests missed these inputs. No Lean source or theorem statement
changed. These checks cannot establish an infinite-dimensional assertion.

## Reproduce the comparisons

Use a fresh Python 3.12 environment at the repository root. The optional
dependencies are separate from the original Python 3.9 replay.

~~~sh
python -m pip install -r requirements-properties.txt
python -I -B experiments/test_graded_models.py
python -B tests/window_properties.py
~~~

The [Windows record](../../evidence/window-model-review.json) identifies the
source files and versions. All 10 fixed tests passed. With deterministic
Hypothesis generation each comparison passed 1,200 cases. Different inputs
can describe the same space. Each family fails if fewer than 1,000 examples run.

* For widths 1–3 and degrees 0–4, enumerate every word. Compare the full
  diagonal indicator matrix with the computed orthogonal projector, including
  off-diagonal entries. A window wider than the word imposes no condition.
* For widths 1–2 and degrees 0–3, take two rows with integer entries from
  −4 to 4. Solve all translated equations over the rationals. Independently
  form floating generators from the original rows, append redundant complex
  multiples and intersect the window constraints. Compare the dimension,
  projector diagonal and action on every normalized rational basis vector.
  In exact arithmetic, equal dimensions and inclusion determine the subspace.

| Test | Threshold | Reason |
| --- | --- | --- |
| Generator rank | Keep singular values above `1e-10` times the largest after scaling | Ignore rounding noise relative to the generators. An empty span has rank zero. |
| Stacked constraints | Count singular values above `1e-10 * max(1, largest)` | A nominally zero constraint may consist entirely of rounding noise. A relative threshold alone can give it positive rank. |
| Generated projector comparisons | Absolute `1e-9`, relative zero | Entries have magnitude at most one. A factor of ten allows for accumulated products without relaxing comparisons near zero. |
| Dimensions and rational trace | Exact equality | The checks compare integers or fractions. |

Near dependence can change a rank decision across implementations. The
sample does not cover all ranks, degrees, coefficients or hardware. For exact
rational data use `rational_window_basis` with the defining equations.

## Attempts to falsify the fixes

Run `bash scripts/mutation-tests.sh` in a disposable checkout. Mutant P10
restores QR completion and P11 removes the rational conversion. Each must
make its named regression fail after the unchanged test passes. An unmatched
edit is a test harness failure. The December 9 logs predate both controls.
See the [run log](../run-log.md) for individual runs.

For the separate release checks, see [release verification](../release-verification.md).
The code and paper revisions here postdate v0.1.2.
