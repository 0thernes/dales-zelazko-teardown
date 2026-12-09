# Replication

How to reproduce the headline results on your own machine, what you should see, and how to report
what you saw. Nothing here needs network access except the first-time download of the toolchain
and of the Mathlib cache.

## Requirements

- **Operating system.** Windows 11 with Git Bash, or Linux. macOS is untested
  ([LIMITATIONS.md](LIMITATIONS.md#platforms)).
- **Memory.** On the logged Windows run of 2026-12-09 one Lean process that imports Mathlib
  committed 7.6 to 9.0 GB (two of our smaller modules 3.1 and 3.6 GB;
  [evidence/memory-samples.log](evidence/memory-samples.log)). Run **one Lean process at a time**: the scripts do, but do not start a second build,
  an editor's Lean server or another `lake` command meanwhile. Several at once exhausted the
  commit limit of the machine used here (47 GB of RAM, 63 GB commit limit, also running other
  work; [evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log](evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log)).
  We have not measured the minimum memory needed.
- **Disk.** About 7 GB for Mathlib and the other packages in `lean/.lake/packages` (7.1 GB measured
  here).
- **Software.** [elan](https://github.com/leanprover/elan) (it installs the toolchain pinned in
  `lean/lean-toolchain`, Lean 4.33.1), git, bash, Python 3 with the packages pinned in
  `requirements.txt` (numpy 2.0.2; the logged run used Python 3.9.13), and optionally
  [just](https://just.systems) and [tectonic](https://tectonic-typesetting.github.io) (for the
  paper only).

## Steps

```bash
git clone <repository URL> dales-zelazko-teardown
cd dales-zelazko-teardown
bash scripts/dev.sh setup        # or: just setup      (toolchain check, Mathlib cache, numpy)
bash scripts/dev.sh reproduce    # or: just reproduce  (clean build, replay, axioms, tests)
```

`reproduce` deletes `lean/.lake/build` (not the Mathlib cache), then runs, one after another:
`scripts/replay.sh` (hash check, build of the statement and of the upstream proof, the three
guards with their axiom reports, `leanchecker`), `scripts/check_axioms.sh`,
`scripts/negative-tests.sh`, the script tests `tests/test_*.sh`, `scripts/mutation-tests.sh`,
the Python checks, and the build and axiom report of our own library, one Lean target at a time,
followed by `scripts/check_axioms.sh` and `scripts/check_statements.sh` on that report. It writes
`evidence/replay.log`, `evidence/negative-tests.log`, `evidence/script-tests.log`,
`evidence/mutation-tests.log`, `evidence/experiments.log` and `evidence/axioms.log`.
`bash scripts/dev.sh paper` builds the paper and writes `evidence/paper-build.log`.

## Expected results

| Result | Expected value | Tolerance | Runtime on the logged run |
|---|---|---|---|
| Hash of `lean/Upstream/DalesZelazkoDisproof.lean` | `9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd` | exact | seconds |
| Hash of `lean/OMAStatements/S_dales_zelazko_conjecture.lean` | `4c93c815550614cafe139a02ba4c0b1849dd639af2ad44fb1d535c3ee276b498` | exact | seconds |
| Build of statement and proof | exit 0; one warning, `declaration uses sorry`, in the statement file (it states the open problem) | exact | 596 s and 185 s here, on a shared machine (316 s and 76 s in the earlier run) |
| Axioms of `OMA.disproof` and of the two restatements in `Audit/Replay.lean` | `[propext, Classical.choice, Quot.sound]` | exact | 30 s here |
| `leanchecker Upstream.DalesZelazkoDisproof` | exit 0 | exact | 53 s here |
| `scripts/check_axioms.sh` | `RESULT: PASS` | exact | seconds |
| `scripts/negative-tests.sh` | `NEGATIVE TESTS: PASS (26 of 26 checks as expected)` | exact | seconds |
| Axioms of our declarations (`evidence/axioms.log`) | every report lists only `propext`, `Classical.choice` and `Quot.sound` (`wordProducts_const` lists two of them) | exact | 11 minutes here, builds included (3 minutes in the earlier run) |
| Statements of our declarations (`scripts/check_statements.sh`) | `STATEMENTS: PASS (180 lines from 48 #check and #print commands, identical to tests/golden/statements.txt)` | exact | seconds |
| Script tests (`tests/test_*.sh`) | `test_determinism: PASS (two runs with the same seeds, identical output)`, `test_dev_cli: PASS (4 of 4 cases)`, `test_dev_lake_order: PASS (2 of 2 cases)`, `test_dev_python: PASS`, `test_replay: PASS (4 of 4 cases)`, `test_statements: PASS (4 of 4 cases)` | exact | 3 minutes here, 2.5 of them for the determinism test |
| `scripts/mutation-tests.sh` | `MUTATION TESTS: PASS (13 of 13 baselines passed; 34 of 34 mutants caught)` | exact | 10 minutes here |
| Python checks | `8/8 passed` | the tolerances in `experiments/test_graded_models.py` | about 1 minute |

Run times depend on the disk and on the memory available; the statement file, which only imports
Mathlib, can take several minutes because loading Mathlib dominates.

## How to compare

Compare your `evidence/replay.log` and `evidence/axioms.log` with the ones in the repository: the
hash lines must be identical, every step must report `exit=0`, and the `#print axioms` lines must
match word for word, and `scripts/check_statements.sh` must report that the statements equal
`tests/golden/statements.txt`. Line numbers, times and paths may differ.

## Reporting

Once the repository is public, report a replication, successful or not, with the "Replication
report" issue form (`.github/ISSUE_TEMPLATE/replication.yml`), attaching the three logs and your OS,
CPU, memory and the output of `lean --version`. Until then, send the logs to the author.

## Replication log

| Date | Who | Machine and OS | Version | Outcome | Link |
|---|---|---|---|---|---|
| 2026-12-08 | this repository's coordinating AI session | Windows 11 Pro (Insider build 29704), Intel Core Ultra 9 275HX, 47 GB RAM | pre-release | upstream replay passed | [evidence/shared-workspace-runs/replay.log](evidence/shared-workspace-runs/replay.log) |
| 2026-12-08 | separate AI agent sessions of the same owner | Ubuntu under WSL, same computer | upstream proof and `Dichotomy.lean` | passed | [evidence/independent-replays/](evidence/independent-replays/README.md) |
| 2026-12-09 | this repository's coordinating AI session | same machine | working copy after commit e1517bf | `bash scripts/dev.sh reproduce` from a clean build: every step passed, one Lean process at a time | [evidence/earlier-run-2026-12-09-0121/](evidence/earlier-run-2026-12-09-0121/README.md) |
| 2026-12-09 | this repository's coordinating AI session | same machine, shared with another session | commit f6ad243 with uncommitted documentation and evidence; the files checked are identified by the SHA-256 lines in the logs | `bash scripts/dev.sh reproduce` from a clean build: every step passed, one Lean process of this run at a time | [docs/run-log.md](docs/run-log.md), [evidence/replay.log](evidence/replay.log), [evidence/axioms.log](evidence/axioms.log) |

No replication by another person has been recorded yet.
