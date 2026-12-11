# Architecture

How the repository turns two verbatim upstream files and our own Lean library into the logs that
every claim cites, and which step checks what.

## Flow

```mermaid
flowchart TD
  subgraph inputs[Verbatim upstream inputs, never edited]
    S["lean/OMAStatements/S_dales_zelazko_conjecture.lean<br/>(the formal statement)"]
    P["lean/Upstream/DalesZelazkoDisproof.lean<br/>(the claimed disproof, 8,185 lines)"]
  end
  H["evidence/upstream.sha256"] -->|step 1: hashes must match| R
  S --> R["scripts/replay.sh"]
  P --> R
  G["lean/Audit/Replay.lean<br/>(three guards)"] --> R
  R -->|"step 2: lake build<br/>step 3: guards and #print axioms<br/>step 4: leanchecker"| L1["evidence/replay.log"]
  P --> D["lean/DZTeardown/*.lean<br/>(our library)"]
  D --> X["scripts/dev.sh axioms<br/>(one module at a time)"]
  A["lean/Audit/Axioms.lean,<br/>lean/Audit/AxiomsExtras.lean"] --> X
  X -->|"#print axioms"| L2["evidence/axioms.log"]
  L2 --> CS["scripts/check_statements.sh<br/>(#check output equals tests/golden/statements.txt)"]
  L1 --> C["scripts/check_axioms.sh<br/>(only propext, Classical.choice, Quot.sound;<br/>no sorry, axiom, native_decide ... in our sources)"]
  L2 --> C
  F["tests/check_axioms/ (bad inputs)"] --> N["scripts/negative-tests.sh"]
  C -.->|checked by| N
  N --> L3["evidence/negative-tests.log"]
  R -.->|"checked with fake lean and lake by"| ST["tests/test_*.sh"]
  X -.->|checked by| ST
  ST --> L4["evidence/script-tests.log"]
  E["experiments/*.py (numerical checks)"] --> T["just experiments"]
  T --> L5["evidence/experiments.log"]
  N -.-> MT["scripts/mutation-tests.sh<br/>(breaks a copy; a test must fail)"]
  ST -.-> MT
  T -.-> MT
  MT --> L6["evidence/mutation-tests.log"]
```

`just test` runs `scripts/replay.sh`, `scripts/check_axioms.sh`, `scripts/negative-tests.sh`, the
script tests in `tests/`, the mutation tests and the Python tests; `just axioms` builds our library
and checks its axioms; `just reproduce` does both after deleting `lean/.lake/build`. Every Lean
step asks Lake for one target at a time, so one Lean process runs at a time.

## Folders

| Folder | Contents | Edited by us? |
|---|---|---|
| `lean/OMAStatements/`, `lean/Upstream/` | the upstream statement and proof, byte for byte | never (hash-checked) |
| `lean/Audit/` | the replay guards and the axiom reports | yes |
| `lean/DZTeardown/` | our theorems: the dichotomy, its corollaries, facts about the counterexample algebra | yes |
| `upstream/pr/` | verbatim records of the pull request (files, metadata, the platform's check script) | never |
| `audit/` | the referee report on the preprint, the replay notes and the reviewers' raw outputs | yes |
| `paper/` | the write-up (LaTeX; build with `just paper`) | yes |
| `experiments/` | Python numerical checks of Section 5 of the paper | yes |
| `evidence/` | logs and hashes that the claims cite; logs from other sessions are copied unchanged into subfolders | by the scripts, plus hand-written READMEs, hand-copied console and memory logs (docs/run-log.md) and documented redactions |
| `tests/` | negative-test fixtures (`check_axioms/`) and tests of the scripts (`test_*.sh`) | yes |
| `scripts/` | replay, axiom check, negative tests, mutation tests, task runner, repository audit | yes |
| `docs/` | the Build Standard, decisions (`adr/`), configuration, glossary, FAQ, threat model | yes |

## What is trusted

- **Checked by the Lean kernel:** every Lean theorem, the upstream disproof included, at
  compilation and again by `leanchecker` for the upstream module.
- **Checked by our scripts:** the hashes of the upstream files; the axiom lists in the logs; the
  absence of forbidden tokens in our sources. The scripts themselves are checked by
  `scripts/negative-tests.sh` and the tests in `tests/`, and those tests by
  `scripts/mutation-tests.sh`.
- **Not checked by a machine:** that the formal statement says what Dales and Żelazko conjectured
  (reviewed, paper Section 8.2), the paper proofs listed in [LIMITATIONS.md](../LIMITATIONS.md),
  the prebuilt Mathlib cache, and the Lean kernel itself (no independent kernel has been run).

Decisions behind this layout: [adr/](adr/). Pins and environment: [configuration.md](configuration.md).
