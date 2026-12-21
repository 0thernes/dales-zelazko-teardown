# Changelog

All notable changes to this project are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Tests on Linux and Windows compare finite windows with word enumeration and rational elimination. The [review](docs/reviews/window-model.md) gives the worked example, thresholds and reproduction commands.
- The [version check](docs/check_edition.py) compares the annotated tag with the declared version and can verify the published notes and three asset digests.
- A read-only [comparison of all three v0.1.2 source distributions](docs/release-verification.md) and commands to verify the GitHub attestations.

### Fixed

- Redundant or zero generators could enlarge the allowed numerical space. The basis now respects numerical rank. Integer pivots in the rational solver retain exact fractions.
- The paper identifies the older archived versions separately from the corrected code and includes the duplicated-generator example.
- CI downloads the Linux and Windows Elan 4.5.0 release archives directly and verifies their SHA-256 digests before installation.

- Updated citation metadata with the v0.1.2 DOI. Corrected the release history, support and reporting instructions and the dated assessment of the project standards. The earlier Zenodo DOI and Software Heritage snapshot retain their original scope.

## [0.1.2] - 2026-12-10

### Added

- `evidence/ci-linux-2026-12-09/`: the logs of CI run 48307073773 (commit `bce618b`) on GitHub's Ubuntu
  runner, where the replay, the axiom and statement checks, `leanchecker` on our four modules and the
  Python, script, negative and mutation tests all passed. Claims C22 (`leanchecker` on our modules) and
  C23 (the same checks pass on Linux).
- The Zenodo DOIs in CITATION.cff, codemeta.json, the README and the paper: all versions
  10.5281/zenodo.25012387, v0.1.1 10.5281/zenodo.25012388; the Software Heritage snapshot
  swh:1:snp:4adb5a02623ce749e4725c46c7cdd758fcfd54d0 (main at v0.1.1) in CITATION.cff, .zenodo.json and the README.
- `docs/privacy.md`: the personal data the repository holds, why, and how to ask for removal (A45).
- Rows in docs/run-log.md for the pre-checks and the final runs of 2026-12-09, the releases and CI; a
  section on the final runs in audit/REPLAY.md; a summary of hardening pass 2 in audit/REPORT.md;
  threat-model rows for kernel checking switched off, a missing prebuilt Mathlib and Lean under WSL2.

### Changed

- `evidence/independent-replays/` is now `evidence/same-owner-replays/`, and the documents no longer call
  those replays, or our AI reviewers, independent (pass-2 finding H7[4]).
- The purpose line in AGENTS.md, CITATION.cff, codemeta.json, .zenodo.json, repo.yaml and llms.txt says
  the dichotomy shows "when the conjecture does hold", not "exactly when" (H6[3], H7[2]).
- Memory figures read "up to 9.0 GB (most 7.6 to 9.0 GB)" with the smaller modules named, and cite
  evidence/memory-samples.log of the run of 2026-12-09 05:09 UTC; machine and disk figures cite the new
  evidence/machine.log (H5[1], H6[8]).
- CLAIMS.md: C1 (recorded hashes), C3 and C5 (report names checked; the Replay guards), C6 (the exact
  scope of the kernel-checked corollaries), C14 (the answer is in DZ12, Example 3.4), C15 (AI reviewers),
  C16 to C18 (the new checks and mutants), C20 (binder types and definitions), C21 (Windows and Linux
  hashes).
- repo.yaml and docs/standard-applicability.md: A06, A10, A19, A20, A23, A25, A39, A45, B09, B15, B26,
  B35, B38, B40, B42 and B44 follow the release, CI and the pass-2 findings.

### Fixed

- Documents said that `leanchecker` had re-checked our Lean modules and that the current
  `Dichotomy.lean` had been compiled on Linux; both are now true (run of 2026-12-09 and CI), and the
  WSL records are described as an earlier version (H4[1], H6[0]).
- REPLICATION.md quoted the timings and test counts of an earlier run; README said `reproduce` stops when
  any setup fails (only a failed Lean setup stops it) (H6[22]).
- The explanation of the replay log's "tracked files differ" marker, which every run before the fix
  printed (H7[3]).

## [0.1.1] - 2026-12-09

### Changed

- The README, the replication guide, the claims ledger and the repository manifest quote the summary lines of the final clean run (26 negative checks, 34 mutants, 180 statement lines from 48 commands) and name the first public release.

## [0.1.0] - 2026-12-09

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
- Numerical checks of the paper's Section 5 (`experiments/`, log in
  `evidence/experiments.log`), negative tests of the axiom checker (`scripts/negative-tests.sh`,
  fixtures in `tests/check_axioms/`, results in `evidence/negative-tests.log`) and a regression test
  for the interpreter choice (`tests/test_dev_python.sh`); `just test` runs all of them.
- Tests of the scripts with fake `lean`, `lake` and `python` programs (`just script-tests`, log in
  `evidence/script-tests.log`): `tests/test_replay.sh` checks the order of the replay's Lake calls,
  that a changed or unrecorded upstream file stops the replay before any build, and that a failed
  build ends it; `tests/test_dev_lake_order.sh` checks that `just build` and `just axioms` ask Lake
  for one target at a time.
- Mutation tests (`scripts/mutation-tests.sh`, `just mutation-tests`, log in
  `evidence/mutation-tests.log`): each mutant breaks one safeguard of the scripts, or one claim or
  function of the Python tests, in a temporary copy, and the matching test must fail.
- Lean theorem `forall_exists_wordProduct_inv_pow_le_norm`: Corollary 3.5 of the paper for every
  left decomposition constant `C`, not only for some constant; `exists_pos_forall_exists_wordProduct_le_norm`
  is now derived from it.
- `docs/architecture.md`, `docs/configuration.md` and `docs/run-log.md`.
- A golden check of the statements of our theorems (`scripts/check_statements.sh`,
  `tests/golden/statements.txt`): `just axioms` compares the `#check` output of all 35 reported
  declarations with the golden file, so a weakened statement fails although the kernel would
  accept it. Tests: `tests/test_statements.sh`; mutant S10.
- Negative tests of the command boundaries (`tests/test_dev_cli.sh`): an unknown command, an
  unknown setup stack, a malformed release version and a missing log are rejected; mutant S11.
- A determinism test (`tests/test_determinism.sh`): two runs of the Python checks with the same
  seeds print identical output; mutant P9 unseeds the control test and must be caught.
- `just paper` writes `evidence/paper-build.log`, with the SHA-256 of the sources and of the PDF.
- Each log records the SHA-256 of its own driver and fixtures: `scripts/replay.sh` and
  `lean/Audit/Replay.lean` in replay.log, `scripts/negative-tests.sh` and `tests/check_axioms/*` in
  negative-tests.log, `scripts/mutation-tests.sh` in mutation-tests.log.
- Repository files of the owner's Build Standard: task runner, informational CI, claims ledger,
  limitations, replication protocol, citation metadata, agent entry points.

### Changed

- Licensing, by the owner's decision of 2026-12-09: code is MIT OR Apache-2.0 at the user's option
  (new `LICENSE-MIT`; `LICENSE` keeps the Apache-2.0 text); text, the paper, the documentation, the
  audit notes and the logs are CC BY 4.0 (`LICENSE-docs`, which now covers `audit/` and `evidence/`).
  The copyright holder and author is Alexander Stephen Donahue, Independent Researcher
  (ORCID 0009-0006-8168-9648), in the Lean headers, `CITATION.cff`, `codemeta.json`, `.zenodo.json`
  and the paper; the Lean headers no longer say "All rights reserved".
- The four pull-request records in `upstream/pr/` are kept as quoted records with their source, by
  the owner's decision.
- The repository is public at https://github.com/0thernes/dales-zelazko-teardown.
- ADR 0001 had been marked accepted before the owner decided; it is now proposed, in
  `docs/adr/0001-record-architecture-decisions.md` and `docs/adr/README.md`.
- `audit/REPORT.md`: row M03 states the preprint's fibre hypothesis, and the quotation of its
  "second independent 50-module Lean 4 formalization" is verbatim.
- README, REPLICATION.md, CONTRIBUTING.md and docs/faq.md: the command that ran is named as
  `bash scripts/dev.sh reproduce` (`just` was not installed); the behaviour of each command on a
  failure is described correctly; the memory figures follow `evidence/memory-samples.log`; the
  expected axiom list allows the two-axiom report of `wordProducts_const`.
- `docs/FAQ.md`, `docs/GLOSSARY.md` and `docs/THREAT_MODEL.md` are now `docs/faq.md`,
  `docs/glossary.md` and `docs/threat-model.md`, the names the Build Standard's audit looks for.
- Four Lean docstrings (`hasFiniteCodim_augIdeal`, `exists_sub_smul_one_mem_augIdeal`,
  `isMaximal_augIdeal` and the module header of `CounterexampleExtras`) said "codimension one";
  the theorems state that every element is a scalar plus an element of the ideal, which gives
  codimension at most one. The docstrings now say so.
- The Python tests are described as what they are. The C8, C9 and C10 checks assert inequalities
  that hold for every subspace of V_n (the diagonal of a projector sums to its rank and lies in
  [0, 1]; Cauchy-Schwarz), so on correct code they cannot fail: they are consistency checks of the
  paper's identities and of the model code, not falsification tests. A control test,
  `test_axiom_check_detects_a_broken_family`, shows that the checks which depend on the axiom
  H_{m+n} ⊆ H_m ⊗ H_n fail on a family that violates it. The test tags now use the claims ledger
  IDs (C8, C9, C10).
- Paper, from the original of Dixon and Müller (1992), read on 2026-12-09: Remark 5.4 now compares
  the radical J with their Theorem 1 algebra, which is uniformly topologically nil and not
  topologically nilpotent but, by the estimate in their proof, finitely quasinilpotent; so J is
  the example that separates uniform topological nilness from finite quasinilpotence. The SHA-256
  of every copy of the literature read is in `evidence/literature-copies.md`.
- Paper, the other findings of the first hardening pass: Section 2 covers algebras that are not
  unital; the proofs of Corollaries 3.8, 3.10 and 4.3 are complete; FT78 is cited by theorem
  number; Section 5.3 quotes the printed claim and states its witness for every datum; the
  bibliography gains Dixon (1991) and Shul'man (1984) and checked DOIs; quotations of the
  preprint are verbatim.
- Paper: Table 2 now says which parts of Theorem 3.4 and Corollary 3.5 are kernel-checked; the
  introduction and the closing section say that the statements in Table 2 are kernel-checked to
  the extent stated there; Proposition 4.1 is no longer called a special case of Dales and
  Żelazko's Lemma 2.9, which assumes a complex algebra and a two-sided ideal of finite codimension.

### Fixed

- `scripts/dev.sh` took the first working of `python3` and `python`. On Windows these can be
  different installations; setup then tried to build numpy from source into one that lacked the
  pinned version (the build failed and nothing was installed). It now honours `PYTHON`, prefers an
  interpreter that already has the pinned numpy, and skips pip when the pin is met. Regression
  test: `tests/test_dev_python.sh`.
- `just axioms` built the library with a single `lake build DZTeardown`, which compiles independent
  modules in parallel; two Lean processes that import Mathlib can exhaust memory. It now builds one
  module at a time and records the SHA-256 of the sources it checked in `evidence/axioms.log`.
  Regression test: `tests/test_dev_lake_order.sh`.
- `scripts/replay.sh` built both upstream libraries with one `lake build OMAStatements Upstream`.
  On 2026-12-09 Lake then compiled two modules at once, each Lean process committing about 7.6 GB
  (`evidence/interrupted-run-2026-12-09/`). Step 2 now asks Lake for one library at a time.
  Regression test: `tests/test_replay.sh`, case 1.
- `just build` ran a plain `lake build`, which compiles independent modules in parallel. It now
  builds one target at a time, in dependency order. Regression test: `tests/test_dev_lake_order.sh`.
- The test of Theorem 5.2 also used window constraints with dim U = 2, whose fibers vanish for
  n ≥ 3, and skipped those fibers without saying so; such a model is not a graded Hilbert datum.
  Every model must now have nonzero fibers. Regression test: `test_zero_fiber_is_rejected` in
  `experiments/test_graded_models.py` (mutant P8 of `scripts/mutation-tests.sh`).
