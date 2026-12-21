# Replication

How to reproduce the headline results on your own machine, what you should see, and how to report
what you saw. Nothing here needs network access except the first-time download of the toolchain
and of the Mathlib cache.

## Requirements

- **Operating system.** Windows 11 with Git Bash, or Linux (tested through CI on GitHub's Ubuntu
  runner: [evidence/ci-linux-2026-12-09/](evidence/ci-linux-2026-12-09/)). macOS is untested
  ([LIMITATIONS.md](LIMITATIONS.md#platforms)).
- **Memory.** In the sampled Windows run of 2026-12-09 (05:09 to 05:37 UTC) one Lean process that
  imports Mathlib committed up to 8.94 GB (most 7.6 to 8.9 GB; `Dichotomy.lean` and
  `Corollaries.lean` 3.1 and 3.7 GB; `leanchecker` on our modules 1.6 to 6.4 GB;
  [evidence/memory-samples.log](evidence/memory-samples.log), which sees Windows processes only, not
  Lean inside WSL2). The replay's warning about another running Lean process does not stop it. Run **one Lean process at a time**: the scripts do, but do not start a second build,
  an editor's Lean server or another `lake` command meanwhile. Several at once exhausted the
  commit limit of the machine used here (47.4 GiB of RAM, 63.4 GiB commit limit, [evidence/machine.log](evidence/machine.log); also running
  other work; [evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log](evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log)).
  We have not measured the minimum memory needed.
- **Disk.** About 7 GB for Mathlib and the other packages in `lean/.lake/packages` (7.08 GiB measured
  here, [evidence/machine.log](evidence/machine.log)).
- **Software.** [elan](https://github.com/leanprover/elan) (it installs the toolchain pinned in
  `lean/lean-toolchain`, Lean 4.33.1), git, bash, Python 3.9 to 3.12 with the packages pinned in
  `requirements.txt` (numpy 2.0.2, whose wheels cover those versions; the logged runs used Python
  3.9.13 on Windows and 3.9.25 in CI). On Debian or Ubuntu the system Python is externally managed
  (PEP 668): use `python3 -m venv .venv && .venv/bin/pip install -r requirements.txt` (the package
  python3-venv provides venv), then run with `PYTHON=.venv/bin/python`; and optionally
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

The targets for the numerical and mutation tests include the December 20
changes. Times elsewhere in this table are from the earlier replay. For
the two additional families of generated cases, follow the [finite model
review](docs/reviews/window-model.md). The historical December 9 transcript
has 8 fixed tests, 13 baselines and 34 mutants.

| Result | Expected value | Tolerance | Runtime on the logged run |
|---|---|---|---|
| Hash of `lean/Upstream/DalesZelazkoDisproof.lean` | `9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd` | exact | seconds |
| Hash of `lean/OMAStatements/S_dales_zelazko_conjecture.lean` | `4c93c815550614cafe139a02ba4c0b1849dd639af2ad44fb1d535c3ee276b498` | exact | seconds |
| Build of statement and proof | exit 0; one warning, `declaration uses sorry`, in the statement file (it states the open problem) | exact | 432 s and 80 s on Windows in the logged run; 13 s and 91 s on CI's Linux runner |
| Axioms of `OMA.disproof` and of the two restatements in `Audit/Replay.lean` | `[propext, Classical.choice, Quot.sound]` | exact | 20 s here, 5 s on CI |
| `leanchecker Upstream.DalesZelazkoDisproof` | exit 0 | exact | 32 s here, 19 s on CI |
| `scripts/check_axioms.sh` | `RESULT: PASS` | exact | seconds |
| `scripts/negative-tests.sh` | `NEGATIVE TESTS: PASS (26 of 26 checks as expected)` | exact | seconds |
| Axioms of our declarations (`evidence/axioms.log`) | every report lists only `propext`, `Classical.choice` and `Quot.sound` (`wordProducts_const` lists two of them) | exact | 5 minutes here, builds and `leanchecker` included; 70 s on CI |
| Statements of our declarations (`scripts/check_statements.sh`) | `STATEMENTS: PASS (180 lines from 48 #check and #print commands, identical to tests/golden/statements.txt)` | exact | seconds |
| `leanchecker` on each of our four modules (in `just axioms`) | `leanchecker DZTeardown.<module>: exit=0 seconds=…`, four lines | exact | about 20 s each here, 5 s on CI |
| Script tests (`tests/test_*.sh`) | `test_determinism: PASS (two runs with the same seeds, identical output)`, `test_dev_cli: PASS (8 of 8 cases)`, `test_dev_lake_order: PASS (3 of 3 cases; evidence/axioms.log unchanged)`, `test_dev_python: PASS`, `test_replay: PASS (6 of 6 cases)`, `test_statements: PASS (8 of 8 cases)` | exact | 3 minutes here, 2.5 of them for the determinism test |
| `scripts/mutation-tests.sh` | `MUTATION TESTS: PASS (15 of 15 baselines passed; 36 of 36 mutants caught)` | exact | see the run log |
| Python checks | `10/10 passed` | the tolerances in `experiments/test_graded_models.py` | see the run log |

Run times depend on the disk and on the memory available; the statement file, which only imports
Mathlib, can take several minutes because loading Mathlib dominates.

## How to compare

Compare your `evidence/replay.log` and `evidence/axioms.log` with the ones in the repository: the
hash lines must be identical, every step must report `exit=0`, and the `#print axioms` lines must
match word for word, and `scripts/check_statements.sh` must report that the statements equal
`tests/golden/statements.txt`. Line numbers, times and paths may differ.

## Reporting

Report a replication, successful or unsuccessful, with the "Replication
report" issue form (`.github/ISSUE_TEMPLATE/replication.yml`), attaching the three logs and your OS,
CPU, memory and the output of `lean --version`. Check the logs for personal paths and credentials before posting.

## Replication log

| Date | Who | Machine and OS | Version | Outcome | Link |
|---|---|---|---|---|---|
| 2026-12-08 | this repository's coordinating AI session | Windows 11 Pro (Insider build 29704), Intel Core Ultra 9 275HX, 47 GB RAM | pre-release | upstream replay passed | [evidence/shared-workspace-runs/replay.log](evidence/shared-workspace-runs/replay.log) |
| 2026-12-08 | separate AI agent sessions of the same owner | Ubuntu under WSL, same computer | upstream proof and `Dichotomy.lean` of commit `3a0d729` | passed | [evidence/same-owner-replays/](evidence/same-owner-replays/README.md) |
| 2026-12-09 | this repository's coordinating AI session | same machine | working copy after commit e1517bf | `bash scripts/dev.sh reproduce` from a clean build: every step passed, one Lean process at a time | [evidence/earlier-run-2026-12-09-0121/](evidence/earlier-run-2026-12-09-0121/README.md) |
| 2026-12-09 | this repository's coordinating AI session | same machine, shared with another session | commit f6ad243 with uncommitted documentation and evidence; the files checked are identified by the SHA-256 lines in the logs | `bash scripts/dev.sh reproduce` from a clean build: every step passed, one Lean process of this run at a time | [docs/run-log.md](docs/run-log.md), [evidence/replay.log](evidence/replay.log), [evidence/axioms.log](evidence/axioms.log) |
| 2026-12-09 05:09 | this repository's coordinating AI session | same machine | commit `c923e3a` | `bash scripts/dev.sh reproduce` from a clean build: every step passed, one Lean process at a time (122 memory samples); its logs were overwritten by the next run, except the memory samples | [evidence/memory-samples.log](evidence/memory-samples.log) |
| 2026-12-09 07:25 | another AI session of the same owner | same machine, which another session also used | commit `c923e3a` | `bash scripts/dev.sh reproduce` from a clean build: every step passed | [evidence/reproduce-console.log](evidence/reproduce-console.log) |
| 2026-12-09 12:57 | CI (GitHub Actions run 48307073773) | GitHub's Ubuntu runner (Linux) | commit `bce618b` (v0.1.1) | replay, axiom and statement checks, `leanchecker` on our modules, Python, script, negative and mutation tests: every step success | [evidence/ci-linux-2026-12-09/](evidence/ci-linux-2026-12-09/) |

No replication by another person has been recorded yet.
