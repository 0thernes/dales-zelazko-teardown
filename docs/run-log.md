# Run log

Every recorded run whose output this repository keeps, oldest first. Times are UTC, taken from the
logs themselves. "Here" is the Windows 11 machine of the coordinating AI session; the Linux runs
were made under WSL on the same computer by other agent sessions and copied unchanged
([evidence/same-owner-replays/README.md](../evidence/same-owner-replays/README.md)).

| Start (UTC) | Run | Where | Outcome | Log |
|---|---|---|---|---|
| 2026-12-08 21:58 | Replay of the upstream proof against a guard with the negated statement written out | Linux, other session | `PASS` | [copied-companion-replay.txt](../evidence/same-owner-replays/copied-companion-replay.txt) |
| 2026-12-08 22:00 | `lake update`: workspace created, pinned packages fetched | here, shared workspace | exit 0 | [lake-update.log](../evidence/shared-workspace-runs/lake-update.log) |
| 2026-12-08 22:05 | Replay of the platform's literal target | Linux, other session | elaborated and replayed by the kernel; `OMA.disproof` uses only the three standard axioms | [copied-research-literal-replay.log](../evidence/same-owner-replays/copied-research-literal-replay.log) |
| 2026-12-08 22:18 | `scripts/replay.sh`, first attempt | here, shared workspace | exit 1: root module files missing | [replay-attempt1-missing-root-modules.log](../evidence/shared-workspace-runs/replay-attempt1-missing-root-modules.log) |
| 2026-12-08 22:22 | `scripts/replay.sh`, second attempt | here, shared workspace | exit 1: commit limit reached (several Lean processes) | [replay-attempt2-out-of-memory.log](../evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log) |
| 2026-12-08 22:30 | `scripts/replay.sh` | here, shared workspace | exit 0, all steps passed | [replay.log](../evidence/shared-workspace-runs/replay.log) |
| 2026-12-08 22:39 | `Dichotomy.lean` compiled with warnings as errors, `leanchecker`, axiom audit | Linux, other session | `PASS` | [positive-replay.log](../evidence/same-owner-replays/positive-replay.log) |
| 2026-12-08 22:45 | `lake build DZTeardown` and its axiom report (dichotomy and counterexample) | here, shared workspace | exit 0 | [ours-build.log](../evidence/shared-workspace-runs/ours-build.log) |
| 2026-12-08 22:49 | `lake exe cache get` in this repository | here | exit 0 | [setup.log](../evidence/setup.log) |
| 2026-12-08 23:17 | Python tests | here | 6 of 6 passed | `git show e1517bf:evidence/experiments.log` (the file was overwritten on 2026-12-09) |
| 2026-12-09 00:09 | Axiom report of `Corollaries.lean` and `CounterexampleExtras.lean` | here | exit 0 | `git show e1517bf:evidence/ours-extras.log` (retired: `evidence/axioms.log` now holds these reports) |
| 2026-12-09 00:12 | `scripts/negative-tests.sh` | here | 9 of 9 checks as expected | `git show e1517bf:evidence/negative-tests.log` |
| 2026-12-09 00:28 | `scripts/dev.sh reproduce` with the scripts of commit e1517bf | here | replay `PASS`, negative tests 9 of 9; in step 2 Lake compiled two modules at once (15.2 GB together); stopped at 00:55 while building `DZTeardown.Corollaries`, when the coordinating session ended | [interrupted-run-2026-12-09/](../evidence/interrupted-run-2026-12-09/README.md) |
| 2026-12-09 01:21 | `scripts/dev.sh reproduce` from a clean `lean/.lake/build`, with the scripts that ask Lake for one target at a time | here | every step passed, exit 0 at 01:38; each of the 102 memory samples that caught a Lean process caught exactly one (peak 8.89 GB, the upstream proof) | [reproduce-console.log](../evidence/earlier-run-2026-12-09-0121/reproduce-console.log), [memory-samples.log](../evidence/earlier-run-2026-12-09-0121/memory-samples.log) |
| 2026-12-09 01:23 | `scripts/replay.sh`, in that run, then `scripts/check_axioms.sh` on its log | here | `PASS`: hashes ok; build 316 s and 76 s; guards 19 s; `leanchecker` 35 s; 3 of 3 axiom reports as allowed | [replay.log](../evidence/earlier-run-2026-12-09-0121/replay.log) |
| 2026-12-09 01:31 | `scripts/negative-tests.sh`, in that run | here | 9 of 9 checks as expected | console output in [reproduce-console.log](../evidence/earlier-run-2026-12-09-0121/reproduce-console.log) (its own log was overwritten) |
| 2026-12-09 01:31 | script tests `tests/test_*.sh`, in that run | here | 10 of 10 cases | [script-tests.log](../evidence/earlier-run-2026-12-09-0121/script-tests.log) |
| 2026-12-09 01:31 | `scripts/mutation-tests.sh`, in that run | here | 10 of 10 baselines passed; 17 of 17 mutants caught | console output in [reproduce-console.log](../evidence/earlier-run-2026-12-09-0121/reproduce-console.log) (its own log was overwritten) |
| 2026-12-09 01:34 | Python checks, in that run | here | 8 of 8 passed | [experiments.log](../evidence/earlier-run-2026-12-09-0121/experiments.log) |
| 2026-12-09 01:35 | the axioms step of `scripts/dev.sh reproduce`, in that run: every Lean target built one at a time, then the axiom reports of our declarations | here | 41 reports, `RESULT: PASS` | [axioms.log](../evidence/earlier-run-2026-12-09-0121/axioms.log) |
| 2026-12-09 03:07 | `scripts/dev.sh reproduce` from a clean `lean/.lake/build`, on commit f6ad243 with uncommitted documentation and evidence | here, while another session also ran Lean on the machine | every step passed, exit 0 at 03:49; 229 memory samples caught one of the run's Lean processes and none caught two (peak 8.96 GB, the upstream proof) | [reproduce-console.log](../evidence/reproduce-console.log), [memory-samples.log](../evidence/memory-samples.log) |
| 2026-12-09 03:13 | `scripts/replay.sh`, in that run, then `scripts/check_axioms.sh` on its log | here | `PASS`: hashes ok; build 596 s and 185 s; guards 30 s; `leanchecker` 53 s; 3 of 3 axiom reports as allowed. Step 0 warned that another Lean process, not one of this run, was running | [replay.log](../evidence/replay.log) |
| 2026-12-09 03:28 | `scripts/negative-tests.sh`, in that run | here | 9 of 9 checks as expected | [negative-tests.log](../evidence/negative-tests.log) |
| 2026-12-09 03:28 | script tests `tests/test_*.sh`, in that run | here | 6 tests: 14 of 14 cases, the determinism test and the statement tests pass | [script-tests.log](../evidence/script-tests.log) |
| 2026-12-09 03:30 | `scripts/mutation-tests.sh`, in that run | here | 13 of 13 baselines passed; 20 of 20 mutants caught | [mutation-tests.log](../evidence/mutation-tests.log) |
| 2026-12-09 03:37 | Python checks, in that run | here | 8 of 8 passed | [experiments.log](../evidence/experiments.log) |
| 2026-12-09 03:38 | the axioms step of `scripts/dev.sh reproduce`, in that run: every Lean target built one at a time, then the axiom reports and the statements of our declarations | here | 41 reports, `RESULT: PASS`; 35 statements identical to the golden file | [axioms.log](../evidence/axioms.log) |
| 2026-12-09 03:50 | `scripts/dev.sh paper` | here | exit 0 | [paper-build.log](../evidence/paper-build.log) |
| 2026-12-09 04:31 | `AXIOMS_LOG=… bash scripts/dev.sh axioms` (pre-check of the new Audit lines and of `leanchecker` on our modules) | here | builds and `leanchecker` passed, `RESULT: PASS`; `STATEMENTS: FAIL` because the golden file predated the new lines | scratch log, not kept |
| 2026-12-09 04:47 | the same with binder types shown | here | `leanchecker` 20, 21, 25 and 27 s; the golden file was regenerated from this output | scratch log, not kept |
| 2026-12-09 04:50 | script tests and mutation tests before the final run | here | script tests passed; 33 of 34 mutants caught (S12 survived; its fixture was fixed in `c923e3a`) | overwritten |
| 2026-12-09 05:09 | `scripts/dev.sh reproduce` from a clean build at commit `c923e3a`, with scripts/memory-sampler.ps1 | here | every step passed: 26 negative checks, 34 of 34 mutants, `leanchecker` 20, 18, 24 and 27 s, `STATEMENTS: PASS`; 122 memory samples, never two Lean processes at once; its other logs were overwritten by the next run | [memory-samples.log](../evidence/memory-samples.log) |
| 2026-12-09 07:25 | `scripts/dev.sh reproduce` from a clean build at commit `c923e3a`, by another AI session of the same owner | here, while another session also used the machine | every step passed | [reproduce-console.log](../evidence/reproduce-console.log) and the logs it lists |
| 2026-12-09 12:54 and 12:57 | releases v0.1.0 and v0.1.1 (CI and release workflows) | GitHub | published; Zenodo archived v0.1.1 as doi:10.5281/zenodo.25012388 (all versions: doi:10.5281/zenodo.25012387) | https://github.com/0thernes/dales-zelazko-teardown/releases |
| 2026-12-09 12:57 | CI run 48307073773 on commit `bce618b` | GitHub's Ubuntu runner | every job success: replay (13, 91, 5 and 19 s), axiom and statement checks, `leanchecker` 5, 4, 5 and 6 s, Python 8 of 8, 26 negative checks, 34 of 34 mutants | [ci-linux-2026-12-09/](../evidence/ci-linux-2026-12-09/) |
| 2026-12-11 00:19 | Software Heritage save request 2748815 for the repository | Software Heritage | archived: snapshot `swh:1:snp:4adb5a02623ce749e4725c46c7cdd758fcfd54d0` (main at `bce618b`, v0.1.1) | https://archive.softwareheritage.org/swh:1:snp:4adb5a02623ce749e4725c46c7cdd758fcfd54d0 |
| 2026-12-20 20:48 | `bash scripts/dev.sh experiments` | Windows, Python 3.9.13 and NumPy 2.0.2 | All 10 tests passed. | [Source hashes and output](../evidence/experiments.log). |
| 2026-12-20 21:05 | [Numerical and metadata review](reviews/window-model.md) | Windows, Python 3.12.10 | 10 fixed tests, 1,200 coordinate cases, 1,200 rational comparisons and six negative metadata tests passed. Verified v0.1.2 notes and downloads. The revised paper built in 19 pages. | [Record and source hashes](../evidence/window-model-review.json). |

Runs that were stopped by us are listed only when they left a log in the repository. Each new run
of `just test`, `just axioms` or `just reproduce` overwrites `evidence/replay.log`,
`evidence/negative-tests.log`, `evidence/script-tests.log`, `evidence/mutation-tests.log`,
`evidence/experiments.log` and `evidence/axioms.log`; add a row here when you commit new logs.
`evidence/reproduce-console.log` (the console output of `scripts/dev.sh reproduce`, captured by
the shell that started it and copied by hand) and `evidence/memory-samples.log` (written by the
sampling loop of `scripts/memory-sampler.ps1`) are not written by `just`.
