# Independent replays by other agent sessions

These records were **not produced by this repository's scripts**. They were made on 2026-12-08 by
separate AI agent sessions working for the same owner in sibling folders on the same computer,
using Ubuntu under WSL (Linux) rather than the Windows build used for `../shared-workspace-runs/`.
They are copied here unchanged, on 2026-12-08 at 23:18 UTC, as corroborating evidence. Their
SHA-256 hashes are in `SHA256SUMS`.

| File | What it records |
| --- | --- |
| `positive-replay.log`, `positive-replay.sh`, `positive-axioms.lean` | Compilation of our `lean/DZTeardown/Dichotomy.lean` (SHA-256 `696229b4…0c08`, the same file as in this repository) with Lean 4.33.1 on Linux, with `-DwarningAsError=true`; `leanchecker` replay of the compiled module; and an axiom audit of 14 declarations that fails on any axiom other than `propext`, `Classical.choice`, `Quot.sound`. Result line: `PASS`. |
| `copied-companion-replay.txt` | A replay of the submitted upstream proof against a guard with the negated statement written out, by a session working in a sibling folder (redacted copy; the provenance file lists the original hash). |
| `copied-research-literal-replay.log` | A replay of the literal platform target by a third session. |
| `copied-replay-provenance.md` | That session's own provenance notes for the two records above (inputs, hashes, transformations). |

What these records add: the upstream disproof and our dichotomy theorem were each compiled and
re-checked on a second operating system by a second operator, with the same pinned toolchain.
What they do not add: they use the same Lean kernel and the same Mathlib commit, so they do not
guard against a defect shared by all builds of Lean 4.33.1 or of Mathlib `0df444a3`.
