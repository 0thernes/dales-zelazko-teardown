# Changelog

All notable changes to this project are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Kernel replay of the claimed disproof of the Dales–Żelazko conjecture (pull request
  lefttosolve2/open-math-agents#227766) with the platform's pinned toolchain: the verbatim
  upstream files with their hashes, three guards that restate the negated conjecture,
  `#print axioms` reports and `leanchecker` (`scripts/replay.sh`, `audit/REPLAY.md`,
  `evidence/replay.log`).
- Lean library `DZTeardown`: the finiteness dichotomy for finitely generated left ideals of finite
  codimension (`Dichotomy.lean`); its corollaries for finitely quasinilpotent, principal and
  commuting generating families (`Corollaries.lean`); and the radical structure of the
  counterexample algebra (`Counterexample.lean`, `CounterexampleExtras.lean`). Axiom reports in
  `evidence/axioms.log`.
- Audit of the preprint by twenty AI reviewers with a skeptic pass for every finding graded major
  (`audit/REPORT.md`, `audit/results/`).
- Paper `paper/main.tex`: the replay, the dichotomy, the corrected Corollary 1.2, the consequences
  for radical Banach algebras, the history of the problems involved and the audit's errata.
- Falsification tests for the paper's Section 5 (`experiments/`), negative tests of the axiom
  checker (`scripts/negative-tests.sh`, fixtures in `tests/check_axioms/`, results in
  `evidence/negative-tests.log`) and a regression test for the interpreter choice
  (`tests/test_dev_python.sh`); `just test` runs all of them.
- Repository files of the owner's Build Standard: task runner, informational CI, claims ledger,
  limitations, replication protocol, citation metadata, agent entry points.

### Fixed

- `scripts/dev.sh` took the first working of `python3` and `python`. On Windows these can be
  different installations; setup then tried to build numpy from source into one that lacked the
  pinned version (the build failed and nothing was installed). It now honours `PYTHON`, prefers an
  interpreter that already has the pinned numpy, and skips pip when the pin is met. Regression
  test: `tests/test_dev_python.sh`.
- `just axioms` built the library with a single `lake build DZTeardown`, which compiles independent
  modules in parallel; two Lean processes that import Mathlib can exhaust memory. It now builds one
  module at a time and records the SHA-256 of the sources it checked in `evidence/axioms.log`.

No version has been released or tagged yet. `VERSION` holds 0.1.0, the version the first release
will carry; at that release the entries above move under a `## [0.1.0] - YYYY-MM-DD` heading.
