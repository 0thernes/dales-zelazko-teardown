# 0002. Keep the upstream files verbatim and the toolchain pinned to the upstream checker's

- Status: proposed
- Date: 2026-12-08
- Decider: Alexander Stephen Donahue (0thernes)

TODO(fill): owner decides whether to accept, amend or reject this proposal; then set the status here and in docs/adr/README.md.

## Context

The repository audits a claimed disproof submitted as pull request lefttosolve2/open-math-agents#227766. An audit is only meaningful if it checks exactly the files that were submitted, with the toolchain the submission was checked against.

- The statement file and the proof file are stored verbatim in lean/OMAStatements/ and lean/Upstream/, and the other pull request files in upstream/pr/. Their SHA-256 hashes are recorded in evidence/upstream.sha256.
- The Lean toolchain (leanprover/lean4:v4.33.1 in lean/lean-toolchain) and the Mathlib commit (0df444a360eaa60ab8c11dca51a86af692955474 in lean/lake-manifest.json) equal the pins in upstream/pr/formal-conjectures.lean-toolchain and upstream/pr/formal-conjectures.lake-manifest.json: the pin files of the formal-conjectures checkout that the platform's upstream/pr/VERIFY.md uses for checking.
- Our own theorems live in a separate Lake library, DZTeardown, so they can change without touching the upstream files.

## Decision

1. Never edit, reformat or re-encode the files in lean/Upstream/, lean/OMAStatements/ and upstream/. scripts/replay.sh compares the two Lean files with their recorded hashes before it builds anything, and stops on a mismatch.
2. Mark those paths and evidence/ as `-text` in .gitattributes and unset all EditorConfig rules for them, so neither git nor an editor changes their bytes.
3. Keep lean/lean-toolchain and the Mathlib pin equal to the upstream checker's pins while the audit is the subject of the work.
4. Never run the upstream shell scripts; the replay runs only `lake build`, `lake env lean` on our guard file, and `lake env leanchecker`.

## Alternatives considered

- Upgrade to Lean 4.35.0 or later to use `lake check --paranoid` and `lake comparator`, which the owner's research playbook recommends and which first ship with 4.35.0. Rejected for now: the replay would then check the proof under a different toolchain and Mathlib than the one it was submitted against, so a pass or a failure would no longer be evidence about the submission itself. A second, separate run on a newer toolchain could be added later as extra evidence.
- Copy the upstream statement into our own library and edit it (for example to remove its `sorry`). Rejected: the audit must check the statement exactly as posed.

## Consequences

- The build prints `declaration uses sorry` for the verbatim statement file, which states the open problem with `sorry`. This is expected; the replay checks a proof of the negation of the statement's type, and scripts/check_axioms.sh fails if `sorryAx` appears in any axiom report.
- The independent checks that need Lean 4.35.0 or later (`lake check --paranoid`, `lake comparator`) are not available under the pin; other independent kernels (for example nanoda or lean4lean on an export) would need their own setup.
- Any change to the pins or to an upstream file needs a new ADR that supersedes this one.
