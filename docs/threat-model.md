<!--
Started as a skeleton on 2026-12-08 and filled on 2026-12-09 (UTC). Fill it from real checks only (hard rule R6).
Standard item and its exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

B36 Threat model [recommended]
  How: Write docs/threat-model.md: assets, trust boundaries and entry points (with a data-flow sketch), threats per boundary
  using STRIDE (or the OWASP LLM Top 10 for AI features, including prompt injection and tool abuse), the mitigation for
  each, and the test or check that proves it. Revisit it when the architecture changes.
  Done when: docs/threat-model.md lists assets, entry points and threats with a mitigation and a linked test or check for
  each, and is dated within the last major release.
-->

# Threat model

- Date: 2026-12-08, updated 2026-12-09 and 2026-12-11 (UTC). Based on [scripts/replay.sh](../scripts/replay.sh), [scripts/check_axioms.sh](../scripts/check_axioms.sh), [scripts/dev.sh](../scripts/dev.sh) and [.github/workflows/](../.github/workflows/) as they stood on that date, on [audit/REPLAY.md](../audit/REPLAY.md) and on section 3.6 (trust base) of [audit/REPORT.md](../audit/REPORT.md).
- Scope: the kernel replay of the upstream proof (scripts/replay.sh, [lean/Audit/Replay.lean](../lean/Audit/Replay.lean)); the build and axiom check of this repository's own Lean theorems (`scripts/dev.sh axioms`, scripts/check_axioms.sh); the CI and release workflows; and the documents that report the results. Out of scope: the mathematics of the preprint and of our paper (audit/REPORT.md), the platform's own checker and servers, and the security of the owner's GitHub account.
- Revisit when the Lean or Mathlib pin changes, when an upstream file is added, when a workflow changes, and before the repository is published.

## Assets

1. The replay verdict: the upstream file proves the negation of the formal statement, and its axiom reports list only `propext`, `Classical.choice` and `Quot.sound` (audit/REPLAY.md).
2. The verbatim upstream files (lean/Upstream/, lean/OMAStatements/, upstream/pr/) and their SHA-256 values in [evidence/upstream.sha256](../evidence/upstream.sha256).
3. This repository's own Lean theorems ([lean/DZTeardown/](../lean/DZTeardown/)) and their axiom reports.
4. The logs in [evidence/](../evidence/), which the claims in [CLAIMS.md](../CLAIMS.md) and the paper point to.
5. The build machine and the CI runners. Building a Lean file runs code from that file.
6. The accuracy of what README.md, CLAIMS.md, [LIMITATIONS.md](../LIMITATIONS.md) and the paper say was checked, and how.
7. The owner's privacy: published files must not carry user names, email addresses or other personal data. Absolute paths to the owner's workspace and to session scratchpads remain in some audit records as provenance pointers (the owner decided on 2026-12-09 to publish everything).

## Entry points and trust boundaries

Data flow. Numbers mark the boundaries listed below.

```
  pull request lefttosolve2/open-math-agents#227766 (untrusted)
        | (1) copied verbatim; SHA-256 recorded in evidence/upstream.sha256
        v
  lean/Upstream/DalesZelazkoDisproof.lean, lean/OMAStatements/S_dales_zelazko_conjecture.lean
        | (2) scripts/replay.sh step 1: SHA-256 check, stop before any build on a mismatch
        v
  lake build  <-- (3) Mathlib .olean files from `lake exe cache get` (scripts/dev.sh setup lean)
              <-- (4) Lean 4.33.1, installed by elan from lean/lean-toolchain
        |
        +--> lean/Audit/Replay.lean: three guards and #print axioms (step 3)
        |    lake env leanchecker Upstream.DalesZelazkoDisproof (step 4)   --> evidence/replay.log
        |
        +--> lean/DZTeardown/, lean/Audit/Axioms*.lean (scripts/dev.sh axioms) --> evidence/axioms.log
                                                                                      |
                              (5) scripts/check_axioms.sh reads both logs <-----------+
                                        |
                                        v
             (6) CLAIMS.md, README.md, LIMITATIONS.md, paper/  --> (7) publication on GitHub and Zenodo

  (8) CI: GitHub-hosted runners run the same scripts, with pinned actions and downloaded tools.
```

1. Pull request into this repository. The pull request's files are untrusted. They were copied by hand, unchanged, and hashed.
2. Upstream files into the build. scripts/replay.sh hashes the two Lean files and stops if either differs from its recorded value.
3. Mathlib cache into the build. `lake exe cache get` downloads pre-built .olean files for the Mathlib commit pinned in lean/lake-manifest.json. Lean loads imported declarations from these files without checking them again.
4. Toolchain into the build. elan installs the release named in lean/lean-toolchain (leanprover/lean4:v4.33.1).
5. Build output into evidence. The logs are plain text written by the scripts; scripts/check_axioms.sh reads them.
6. Evidence into documents. People and AI agents write the documents from the logs.
7. Documents into public view.
8. CI. GitHub runs the workflows with the actions and tools that they download.

## Threats

STRIDE letters: S spoofing, T tampering, R repudiation, I information disclosure, D denial of service, E elevation of privilege. Classes are the repository's finding classes.

| Boundary | Threat | STRIDE | Mitigation | Test or check |
|---|---|---|---|---|
| 1, 2 | Code in an upstream Lean file runs during elaboration (macros, elaborators, `#eval`, `run_cmd`, `initialize`, `@[extern]`, `implemented_by`) with the rights of the user who builds it, and could change files or logs. | E, T | The scan in audit/REPLAY.md ("Static inspection of the proof file") found none of these constructs in the proof file; its only imports are the statement file and Mathlib. The statement file (33 lines) imports only Mathlib and holds one theorem, proved by `sorry`. The hash check (row 2) makes every later build run exactly the scanned bytes. | audit/REPLAY.md, done once by hand. Hole: no script repeats the scan; scripts/check_axioms.sh scans only lean/DZTeardown.lean, lean/DZTeardown/ and lean/Audit/. |
| 2 | A changed upstream Lean file (edited by mistake or on purpose) is built and reported as the upstream proof. | T | scripts/replay.sh step 1 compares the SHA-256 of both Lean files with evidence/upstream.sha256 and stops before any build on a mismatch. [.gitattributes](../.gitattributes) marks the verbatim folders `-text`, so a Windows checkout does not change their line endings. The proof file's hash also appears in the platform's submission record ([upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json](../upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json)) and in audit/REPORT.md, so a changed hash file can be detected. | The "hash ok" lines of step 1 in the replay log. [tests/test_replay.sh](../tests/test_replay.sh) cases 2 and 3 plant a changed proof file and remove a recorded hash; the script must stop with exit status 1 before any build (evidence/script-tests.log). Mutant S2 of [scripts/mutation-tests.sh](../scripts/mutation-tests.sh) disables the check and shows that these cases then fail. |
| 3 | A poisoned or corrupted Mathlib cache supplies imported declarations that were never checked by the kernel on this machine. Or lean/lake-manifest.json is changed to point at another Mathlib. | T | The cache is fetched for the Mathlib commit pinned in lean/lake-manifest.json. Step 0 of scripts/replay.sh logs the SHA-256 of that file, but nothing compares it with a recorded value. | None yet. `leanchecker` ran without `--fresh` (audit/REPLAY.md, "What this replay does not show"; audit/REPORT.md T01). A check would be `lake env leanchecker --fresh Upstream.DalesZelazkoDisproof` or a build of Mathlib from source. |
| 4 | A soundness bug in the Lean kernel accepts an invalid proof. | S | The pinned release is not affected by bug 14576 (audit/REPORT.md T04). The three runtime fixes of v4.34.1 that 4.33.1 lacks each need at least 18 GB of free memory, multithreaded checking or inputs over 100 GB (T02). `leanchecker` replays the module through the kernel a second time, but it is the same kernel. | None independent. Hole: no second kernel (for example nanoda on a `lean4export` dump) has checked the proof (audit/REPORT.md T01; LIMITATIONS.md). |
| 2, 5 | Axiom smuggling: a proof that rests on `sorry`, an `axiom` declaration or `native_decide` is reported as a proof. | S | Guards 1 and 2 in lean/Audit/Replay.lean are the term `OMA.disproof` itself, and guard 3 is derived from guard 2. The axiom reports of `OMA.disproof` and of guards 2 and 3 are printed by this separate file after the build, not by the submission itself (compare audit/REPORT.md T03). scripts/check_axioms.sh fails on any axiom outside `propext`, `Classical.choice` and `Quot.sound`, on a log without a report, and on `sorry`, `admit`, `native_decide`, `implemented_by`, `@[extern` or an `axiom` declaration in our own sources. | [evidence/negative-tests.log](../evidence/negative-tests.log): 9 of 9 checks as expected (a report with `sorryAx`, an extra axiom in a wrapped list, a log with no report, a planted `sorry` and a planted `axiom cheat : False`). The log records the SHA-256 of the checker it tested; compare it with the current scripts/check_axioms.sh before relying on it. Mutants S4 to S7 of scripts/mutation-tests.sh weaken the checker four ways (accept `sorryAx`, accept a log without a report, stop looking for `sorry`, stop flagging `axiom`), and the negative tests must fail each time (evidence/mutation-tests.log). |
| 5, 6 | A statement of our own theorems is weakened (an added hypothesis, a weaker conclusion) while Table 2 and CLAIMS.md still describe the stronger one; the kernel accepts the weaker theorem. | T | `just axioms` runs [scripts/check_statements.sh](../scripts/check_statements.sh), which compares the printed statements of all 41 reported declarations, with binder types, and the bodies of the five definitions they use (180 lines) in evidence/axioms.log with [tests/golden/statements.txt](../tests/golden/statements.txt); changing the golden file is an edit that shows in the diff. | [tests/test_statements.sh](../tests/test_statements.sh) (a weakened statement is rejected); mutant S10 of scripts/mutation-tests.sh disables the comparison and must be caught. |
| 2 | A weakened or swapped statement: the upstream proof refutes something other than the conjecture. | S | Guard 2 (`DZTeardown.Replay.not_dalesZelazko`) writes the conjecture out in full in our own file and must be proved by `OMA.disproof`. Guard 1 refutes the type of the hash-pinned statement, and guard 3 states the witness form. Whether the formal statement says what Dales and Żelazko conjectured is reviewed in audit/REPORT.md. | Step 3 of the replay log: exit 0 and three axiom reports. |
| 5, 6 | A forged, edited or stale log is presented as the result of the current code. | R, T | Each log records its start time, the toolchain and the SHA-256 of the files it checked (step 0 of scripts/replay.sh; the source hashes at the top of [evidence/axioms.log](../evidence/axioms.log), evidence/script-tests.log, evidence/experiments.log and evidence/mutation-tests.log). `just reproduce` rebuilds and regenerates evidence/replay.log and evidence/axioms.log. A release adds SHA256SUMS and, on public repositories, build provenance attestations. | Compare the hashes in a log with `sha256sum` of the current files, or rerun `just reproduce` ([REPLICATION.md](../REPLICATION.md)). The replay that audit/REPLAY.md reports is [evidence/shared-workspace-runs/replay.log](../evidence/shared-workspace-runs/replay.log); its SHA-256 is given there. |
| 8 | A compromised GitHub Action, or a tool that CI downloads, changes a run or misuses its token. | T, E | Every action is pinned by full commit SHA. CI has `permissions: contents: read`; only the release workflow can write. gitleaks, osv-scanner and the elan installer scripts are checked against SHA-256 values before use. Not pinned by hash: the elan binary that the installer downloads (an open marker in ci.yml), the Mathlib cache (row 3), the Python build installed by actions/setup-python and the `just` version installed by extractions/setup-just. | The `uses:` lines and the `sha256sum -c` and `Get-FileHash` lines in [ci.yml](../.github/workflows/ci.yml) and [release.yml](../.github/workflows/release.yml). The workflows have never run: the repository has no remote. |
| 6, 7 | Overclaiming: a document says that something was machine-checked, replayed or reviewed when it was not, or presents a paper proof as a Lean result. | S, R | Each claim in CLAIMS.md carries an evidence level (kernel-checked, paper proof, numerical, consistency check, review, record; [docs/paper-requirements.md](paper-requirements.md)) and a link to its evidence. LIMITATIONS.md lists what is not checked. The AI-use statement says that the mathematical review was done by AI reviewers and has not been refereed. This is the failure the audit found in the preprint (audit/REPORT.md V01). | A reader compares CLAIMS.md with the logs. Hole: no script checks that a claim marked Lean names a declaration listed in lean/Audit/Axioms.lean or lean/Audit/AxiomsExtras.lean. |
| 6, 7 | Personal data (a local user name, an absolute local path) in a log or document becomes public. | I | Two logs in evidence/shared-workspace-runs/ were redacted on 2026-12-09 (UTC); audit/REPLAY.md lists their SHA-256 before and after. AGENTS.md says to write no email address anywhere. | Search before publishing, for example `grep -rnE '[A-Za-z]:[\\/]+Users[\\/]' .`. On 2026-12-09 the only unredacted match in evidence/ was a source path compiled into a downloaded Rust program (a panic message in replay-attempt2-out-of-memory.log), not the local user's name. Hole: no script runs this search. |
| 7 | Absolute local paths to the owner's workspace (I:\Dales-Zelazko-Teardown\…) and to a session scratchpad (E:\Temp\…) remain in audit/results/*.json, audit/BRIEF.md and copied replay logs. | I | They hold no user name or email address and are kept as provenance pointers; the notes and scripts they cite are recorded by SHA-256 in audit/work.sha256. | A wider search, `git grep -nE '[A-Za-z]:[/\\]|/mnt/|/root/'`, lists them. |
| 4 | Several Lean processes that import Mathlib run at once and exhaust the machine's commit memory, so builds fail with misleading errors ([replay-attempt2-out-of-memory.log](../evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log)). Self-inflicted, not an attack. One `lake build` call with several targets starts two such processes ([evidence/interrupted-run-2026-12-09/](../evidence/interrupted-run-2026-12-09/README.md): 15.2 GB together). | D | Every Lean step asks Lake for one target at a time: step 2 of scripts/replay.sh and `LEAN_TARGETS` in scripts/dev.sh (`just build`, `just axioms`), since 2026-12-09. Step 0 of scripts/replay.sh warns when another `lean` process is running. AGENTS.md, Known traps. | [tests/test_replay.sh](../tests/test_replay.sh) case 1 and [tests/test_dev_lake_order.sh](../tests/test_dev_lake_order.sh) check the Lake calls; mutants S1 and S9 of scripts/mutation-tests.sh restore one-call builds and must be caught. Hole: another session's Lean process is only warned about, not prevented. |
| 1 | Running the platform's shell scripts (upstream/pr/tools_check.sh) executes untrusted code outside Lean. | E | Never run them ([docs/adr/0002-verbatim-upstream-and-pinned-toolchain.md](adr/0002-verbatim-upstream-and-pinned-toolchain.md); AGENTS.md). | `grep -rn tools_check scripts justfile .github` finds only the comment on line 19 of scripts/replay.sh. |
| 3 | A declaration of our own library is added with kernel checking switched off (`set_option debug.skipKernelTC true`, also possible through `leanOptions` in lean/lakefile.toml), so `#print axioms` stays clean. | S | Since 2026-12-09 the token scan flags `set_option` (pretty-printer options excepted) and `debug.skipKernelTC` in our sources and in lakefile.toml, and `just axioms` replays each of our modules with `leanchecker`, which re-checks every declaration in the kernel. | scripts/negative-tests.sh (planted Skip.lean and Spell.lean); mutants S12 and S15; C22. |
| 4 | The prebuilt Mathlib is missing, so `lake build` would compile Mathlib with many Lean processes at once. | D | `scripts/dev.sh build` and `axioms` and scripts/replay.sh refuse to start without it (since 2026-12-09). | tests/test_replay.sh case 6, tests/test_dev_lake_order.sh; mutants S13 and S14. |
| 4 | Lean processes inside WSL2 run in a virtual machine: the Windows check for a running Lean process and scripts/memory-sampler.ps1 cannot see them, nor can a check inside WSL see Windows processes. | D | Not guarded; REPLICATION.md says so. Run one Lean process at a time across both. | none (blindspot) |
| 7 | A token or key is committed and published. | I | [.gitignore](../.gitignore) excludes `.env`, `.env.*`, `*.pem` and `*.key` files and the build output; gitleaks scans the whole history in CI (report-only). | The security job in ci.yml (gitleaks report). CI ran it on 2026-12-09 (run 48307073773); its findings are in that run's summary, not copied here. |

## Open holes and gaps

Each is also a row above.

- hole: the scan of the upstream files for code that runs during elaboration was done once by hand; no script repeats it.
- hole: another session's Lean process on the same machine is only warned about by scripts/replay.sh, not prevented.
- hole: imported Mathlib declarations come from the downloaded cache and were not checked again (`leanchecker` without `--fresh`); lean/lake-manifest.json is logged by hash but not compared with a recorded value.
- hole: no independent kernel has checked the proof (audit/REPORT.md T01).
- gap: in CI the elan binary is not pinned by hash (open marker in the "Install elan" steps of ci.yml).
- hole: no script cross-checks CLAIMS.md against the axiom reports, and none searches for personal data before publication.
