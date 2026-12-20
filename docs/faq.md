<!--
Started as a skeleton on 2026-12-08 and filled on 2026-12-09 (UTC). Answer only from real runs and real documents (hard rule R6).
Standard item and its exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

A44 FAQ and glossary [recommended]
  How: Keep docs/faq.md with real questions from issues, chats and LLM sessions, each answered with a link to evidence or
  docs, including 'why not use X' and 'what is this not'. Keep docs/glossary.md with each project-specific term, a
  one-sentence definition and where it appears in code, including the ten finding classes and any metaphors versus literal terms.
  Done when: docs/faq.md exists with at least 5 real questions answered with links to evidence or docs, and every
  project-specific term used in the README is defined in docs/glossary.md.
-->

# Frequently asked questions

Questions that came up while the repository was built, from the owner, from AI agent sessions and from the audit. Each answer links to the file that backs it. Terms are defined in the [glossary](glossary.md).

## What is this repository?

An audit of a claimed counterexample to the Dales–Żelazko conjecture: a preprint dated 8 December 2026 and its Lean 4 proof, submitted as pull request lefttosolve2/open-math-agents#227766. It replays the proof with the Lean kernel, reviews the preprint, and adds Lean theorems and a paper on when the conjecture does hold. See [README.md](../README.md), the referee report [audit/REPORT.md](../audit/REPORT.md) and the claims ledger [CLAIMS.md](../CLAIMS.md).

## Is the Dales–Żelazko conjecture really false?

As formalized, yes. The upstream Lean file proves the negation of the formal statement; our replay built it with the platform's pinned toolchain, its axiom reports list only `propext`, `Classical.choice` and `Quot.sound`, and `leanchecker` exited 0 ([audit/REPLAY.md](../audit/REPLAY.md)). That the formal statement says what Dales and Żelazko conjectured was checked by AI reviewers, not by a machine ([LIMITATIONS.md](../LIMITATIONS.md); paper section "Is the formal statement the conjecture?" in [paper/sec-verification.tex](../paper/sec-verification.tex)).

## How can I check it myself?

Install elan and run `just reproduce` (or `bash scripts/dev.sh reproduce`). It deletes lean/.lake/build, fetches the Mathlib cache, runs the tests of `just test` (starting with [scripts/replay.sh](../scripts/replay.sh) and [scripts/check_axioms.sh](../scripts/check_axioms.sh)), then builds and checks our own theorems; the logs go to evidence/replay.log and evidence/axioms.log. The steps are in [REPLICATION.md](../REPLICATION.md), and the run that audit/REPLAY.md reports is [evidence/shared-workspace-runs/replay.log](../evidence/shared-workspace-runs/replay.log).

## What is this repository not?

It did not find the counterexample: the construction and its Lean proof are the preprint's, and this repository checks them. Its review of the mathematics was done by AI reviewers and has not been refereed, no independent kernel has checked the proof, and Mathlib was not checked again (`leanchecker` ran without `--fresh`). [LIMITATIONS.md](../LIMITATIONS.md) has the full list.

## What does it add beyond the replay?

A finiteness dichotomy for finitely generated left ideals of finite codimension (Theorem A) and, from it, a criterion for semilocal algebras (Theorem B): such an algebra is finite-dimensional exactly when its radical is finitely quasinilpotent ([paper/sec-intro.tex](../paper/sec-intro.tex)). For the algebra of the upstream Lean file it proves in Lean that the augmentation ideal is the Jacobson radical, that its elements have spectral radius zero, and that every finite family generating it has positive joint spectral radius ([evidence/axioms.log](../evidence/axioms.log)). Table 2 of the paper ([paper/sec-verification.tex](../paper/sec-verification.tex)) lists which statements are kernel-checked; the rest are paper proofs.

## Did a person review the audit?

No. The findings in [audit/REPORT.md](../audit/REPORT.md) come from twenty AI reviewers; every finding graded fatal or major was re-examined by a separate AI reviewer told to refute it. The report says it has not been reviewed by a human mathematician. The README's AI-use statement, quoted: "The Lean development, the audit and the paper were produced with substantial help from AI systems (Anthropic Claude models), directed by the author, Alexander S. Donahue, who takes responsibility for them. Every statement marked Lean was checked by the Lean kernel; everything else is a paper proof reviewed by AI reviewers and has not been refereed."

## Why does the build print "declaration uses sorry"?

The verbatim statement file lean/OMAStatements/S_dales_zelazko_conjecture.lean states the open problem as a theorem whose proof is `sorry`. The replay proves the negation of that theorem's type, and scripts/check_axioms.sh fails if `sorryAx` appears in any axiom report, so the warning is expected ([ADR 0002, Consequences](adr/0002-verbatim-upstream-and-pinned-toolchain.md#consequences)).

## Why not use a newer tool, such as `lake check --paranoid`?

`lake check --paranoid` and `lake comparator` first ship with Lean 4.35.0, and the repository pins Lean 4.33.1 and the Mathlib commit that the platform checked the submission against. A replay under another toolchain would no longer be evidence about the submission itself; a separate run on a newer toolchain could be added later as extra evidence ([ADR 0002, Alternatives considered](adr/0002-verbatim-upstream-and-pinned-toolchain.md#alternatives-considered)).

## Why are the upstream files never edited, and their scripts never run?

The replay is evidence only for the exact bytes that were submitted, so scripts/replay.sh compares the two upstream Lean files with [evidence/upstream.sha256](../evidence/upstream.sha256) and stops before any build if either differs. The platform's shell scripts are untrusted code and are never run; building a Lean file also runs code from it, which is why the proof file was scanned first ([ADR 0002](adr/0002-verbatim-upstream-and-pinned-toolchain.md), [threat model](threat-model.md)).

## Why did a build fail with "failed to read file ... .olean" or exit code 0xC000012D?

Several Lean processes that import Mathlib were running at once, and Windows hit its commit limit; each such process commits up to 9.0 GB (most 7.6 to 9.0 GB) ([evidence/memory-samples.log](../evidence/memory-samples.log)). Run one Lean process at a time ([evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log](../evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log), [audit/REPLAY.md](../audit/REPLAY.md), and the Known traps in [AGENTS.md](../AGENTS.md)).

## Can I contribute?

Open an [issue](https://github.com/0thernes/dales-zelazko-teardown/issues/new/choose) first (bug, feature or question form) and send small fixes as a patch or fork link in the issue ([CONTRIBUTING.md](../CONTRIBUTING.md)). Report security problems privately, as [SECURITY.md](../SECURITY.md) describes.
