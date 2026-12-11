# Interrupted reproduce run of 2026-12-09

`bash scripts/dev.sh reproduce` on the Windows 11 machine of the coordinating AI session, at commit
`e1517bf` with documentation edits in progress (the replay log says "tracked files differ from
this commit"). It deleted `lean/.lake/build`, fetched the Mathlib cache and started
`scripts/replay.sh` at 2026-12-09T00:28:30Z. The scripts were those of commit `e1517bf`.

| File | What it shows |
|---|---|
| `replay.log` | The replay passed: hashes ok; build exit 0 in 604 s; guards and axiom reports exit 0 in 27 s, each of the three reports listing only `propext`, `Classical.choice`, `Quot.sound`; `leanchecker` exit 0 in 57 s. The statement module alone took 489 s to build and the next modules 16 s, 62 s and 17 s, so most of the time went to the first Lean process of the run; the cause was not measured. |
| `negative-tests.log` | 9 of 9 checks as expected, against the checker of commit `e1517bf`. |
| `axioms-partial.log` | The build of our own library, cut off. `DZTeardown.Dichotomy` built (213 s); the run stopped at 00:55:14Z while `DZTeardown.Corollaries` compiled, when the coordinating session ended. Its console output was lost. |
| `memory-samples.log` | Every 5 seconds from 00:35:30Z, the commit (private bytes) and working set of each Lean process of this run, taken with `Get-CimInstance Win32_Process`. |

What the samples show:

- At 00:37:22Z–00:37:32Z two Lean processes ran at once, `OMAStatements.lean` and
  `Upstream/DalesZelazkoDisproof.lean`, together committing up to 15.2 GB: one call
  `lake build OMAStatements Upstream` let Lake compile two modules in parallel. This is the defect
  fixed in `scripts/replay.sh` (CHANGELOG, Fixed; regression test `tests/test_replay.sh`, case 1).
- Peak commit of one Lean process that imports Mathlib: 7.6 to 7.8 GB for the statement, the
  library roots, the guards and `leanchecker`, and 8.94 GB while compiling the upstream proof.
  The samples cover only the time after 00:35:30Z.

At its start `scripts/replay.sh` warned that another `lean.exe` was running. It was not a process
of this run; most likely it belonged to another session on the same machine.

The run that replaces this one, with the fixed scripts, is recorded in `docs/run-log.md`.

Note (2026-12-11): the marker "tracked files differ from this commit" appeared on every run before
2026-12-09 05:00 UTC, because scripts/replay.sh emptied its own tracked log before it tested the tree. It
does not by itself show that other files were being edited.
