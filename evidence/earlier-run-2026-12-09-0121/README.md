# Clean reproduce run of 2026-12-09, 01:21 to 01:38 UTC

`bash scripts/dev.sh reproduce` on the Windows 11 machine of the coordinating AI session, on the
working copy after commit `e1517bf`, from a deleted `lean/.lake/build`. Every step passed. It was
the first run with the scripts that ask Lake for one target at a time; the run recorded in
`docs/run-log.md` after it, with the final scripts, superseded it.

| File | What it shows |
|---|---|
| `replay.log` | Hashes ok; build 316 s and 76 s; guards 19 s, three axiom reports with only `propext`, `Classical.choice`, `Quot.sound`; `leanchecker` 35 s; `RESULT: PASS`. |
| `axioms.log` | Every Lean target built one at a time; 41 axiom reports; the source of `tests/golden/statements.txt`. |
| `script-tests.log` | The three script tests of that day: 10 of 10 cases. |
| `experiments.log` | 8 of 8 Python checks. |
| `reproduce-console.log` | The console output of the whole run, including the negative tests (9 of 9) and the mutation tests (10 of 10 baselines, 17 of 17 mutants), whose own logs were later overwritten. |
| `memory-samples.log` | 102 samples that caught a Lean process, each with exactly one; peak 8.89 GB. |

The SHA-256 lines at the top of these logs identify the files the run checked. The scripts and
tests changed after this run (commit `f6ad243`), so these hashes describe the earlier versions.
