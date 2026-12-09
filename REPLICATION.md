<!--
SKELETON written by the scaffolding session on 2026-12-08. Fill it from real runs only (hard rule R6).
Standard items and their exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

B43 Replication protocol [core]
  How: Write REPLICATION.md: hardware and OS requirements, exact setup commands, the reproduce command, expected outputs
  with tolerances, expected runtime, how to compare results, and how to report a replication (issue form).
  Done when: Following REPLICATION.md on a second machine reproduces the headline results within the stated tolerances.
  Evidence: REPLICATION.md; second-machine run log

B44 Independent replication [advanced]
  How: Ask a third party (a person or an independent agent run in a fresh environment with no shared state) to follow
  REPLICATION.md. Record their environment, outcome and any differences, and cite it in the README, including failed
  replications.
  Done when: At least one replication report from a different machine and operator is linked from the README with its outcome.

From the owner's research playbook: "An outside person reproduced the build from scratch." (Gold Standard Release
Checklist, item 41). scripts/audit-repo.sh counts a replication-log row only when it starts with a date (| YYYY-...).
-->

# Replication

## Requirements

TODO(coordinator): hardware and OS, free disk for the Mathlib cache, and memory: on Windows one Lean process that imports Mathlib commits about 6 GB, so run one at a time. Versions: the toolchain in lean/lean-toolchain, Python with the packages in requirements.txt, bash.

## Steps

TODO(coordinator): the exact commands, tested on a second machine: clone, `git checkout vX.Y.Z`, `just setup`, `just reproduce` (or `bash scripts/dev.sh setup` and `bash scripts/dev.sh reproduce`).

## Expected results

| Result | Expected value | Tolerance | Runtime |
|---|---|---|---|
| TODO(coordinator) | TODO(coordinator) | TODO(coordinator) | TODO(coordinator) |

## How to compare

TODO(coordinator): compare evidence/replay.log and evidence/axioms.log with the published ones: the hash lines, the exit code of every step, and the `#print axioms` lines.

## Reporting

TODO(coordinator): how to report a replication (issue form) once the repository is public.

## Replication log

| Date | Who | Machine and OS | Version | Outcome | Link |
|---|---|---|---|---|---|

TODO(coordinator): add one row per replication, failed ones included.
