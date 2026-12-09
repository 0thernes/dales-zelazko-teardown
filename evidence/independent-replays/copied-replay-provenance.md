# Provenance of the local replay records

The first two records were copied on 2026-12-08 from two sibling working directories. A third, explicitly excerpted record covers a separate theorem in the teardown workspace. The source labels below are relative to their respective project roots. SHA-256 applies to file bytes. The timestamps inside the logs refer to the original Linux runs. The referee checked the logs, inspected both drivers and reproduced the input and retargeting digests. This copying step did not execute Lean.

| File | Original | Transformation |
|---|---|---|
| [Submitted-source transcript](copied-companion-replay.txt) | `Dales-Zelazko-Companion/evidence/upstream-lean.txt` | Removed only the absolute scratch-directory prefix before `OMAStatements/` in the statement warning. Preserved its module name, location, warning, dependency list, timestamps and final guard result. |
| [Literal-source transcript](copied-research-literal-replay.log) | `Dales-Zelazko-Research/records/literal-replay.log` | Byte-for-byte copy. |

| Item | SHA-256 |
|---|---|
| Companion original | `255975b25d850e565a3878c8eba33810ae270a583e156740f09a88f52541af0e` |
| Companion redacted copy | `2830302b38cc59ab2901e4e20d345f4a8409aa79908fbf0cd0422f5df894127a` |
| Companion driver `tools/replay.sh` | `e448838a4881c0b1d6b0d8eda4756f8673156d14c541bbaab505b335addccf39` |
| Research original and copy | `6eda758e9309822ffa1dfe94b8b405bb4b86976e1809e83ac09af7772019c8b7` |
| Research driver `tools/replay-literal.sh` | `486a76fecd370604f9490282836731a38fd344380800da26a226746f2a7a370a` |

## Inputs and scope

| Artifact | SHA-256 |
|---|---|
| [Manuscript, eight pages](../upstream/paper/dales-zelazko-disproof.pdf) | `df817faf1a5d0d5c7c85630084d50f70d33199c4868fbf994416f5d5816e0c7d` |
| [Submitted proof](../upstream/pr/dales-zelazko-conjecture.proof.lean) | `9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd` |
| [Catalogue statement](../upstream/pr/dales-zelazko-conjecture.statement.lean) | `4c93c815550614cafe139a02ba4c0b1849dd639af2ad44fb1d535c3ee276b498` |
| [Platform manifest](../upstream/pr/formal-conjectures.lake-manifest.json) | `c8ffc0d59f492007162fe54c68396e4b9f2f305fcf69210a7fbaf0b18fcd8cd9` |
| Reconstructed literal-target source, UTF-8 with LF endings | `23130a01951d823030ddd435e8b9de48811e56c7c1eb2598a66dc2ef55ff044d` |

The public PDF attachment, the proof and statement at PR head `a358092faa634f786353a2ae8cd056f1d0bd0394`, the catalogue statement on the base repository’s main branch, and the manifest at formal-conjectures revision `9097e2f90e66d2f6244209cb1c07f7120d17ec53` were independently fetched and hashed. All matched the corresponding local bytes. All 17 entries in the local upstream hash list matched as well. [PDF attachment](https://github.com/user-attachments/files/36046512/dales-zelazko-disproof.pdf) · [Pinned proof](https://github.com/faddat/open-math-agents/blob/a358092faa634f786353a2ae8cd056f1d0bd0394/proofs/dales-zelazko-conjecture.lean) · [Pinned manifest](https://github.com/google-deepmind/formal-conjectures/blob/9097e2f90e66d2f6244209cb1c07f7120d17ec53/lake-manifest.json)

**Companion, 21:58:32–21:59:37 UTC.** The driver checks the manifest revisions, builds the statement and the unmodified submitted file, imports the result into a guard whose expected negative proposition is written out, and checks the transitive axiom list. The warning concerns the catalogue’s admitted positive placeholder. The successful guard reports `propext`, `Classical.choice` and `Quot.sound`.

**Research, 22:05:30–22:08:03 UTC.** The driver removes the statement import, replaces the sole `type_of% @OMA.S_dales_zelazko_conjecture.main` expression with the trimmed text between `theorem main :` and `:= by` in the catalogue statement, and appends an axiom print. The negation surrounding the original expression remains in the file. The log prints the extracted *positive* proposition under its target heading. The sole remaining import is Mathlib. The driver elaborates the module, checks the same three axioms, then invokes `leanchecker -v Literal`. The final timestamp follows successful exit under the driver's fail-on-error setting.

Both runs used Lean 4.33.1 at `819816b2e0a3bf405af45ae5c7af2491d8f5bee6` and the pinned Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. Their drivers use compiled dependency caches. The logs document two procedures on the same mathematical construction. They establish neither a rebuild of every dependency nor an independent proof of the paper’s additional claims.


## Completed local runs in the teardown workspace

The [central Windows log](replay.log) has SHA-256 `52dc8881e47b3ace59eacb4e86305bca4d0ddc331922234a65a73c93b066c1d3`. At 22:42:23 UTC its final records showed build, guard and module-checker exit codes all zero. The [guard source](../lean/Audit/Replay.lean), SHA-256 `165e7861016187178072b25467b89c54d880c76f9e9e84ca257500dbbac08ccf`, tests the catalogue type, the written-out negative and an existential witness form. All three axiom reports list the allowed triple. The central log lives in this workspace and is linked in place.

The [positive-theorem excerpt](copied-positive-replay-excerpt.txt) comes from `evidence/positive-replay.log` in the teardown workspace, SHA-256 `98456a8bd3a9a0296bf1da0ce0b6b9fac70a5234f7100a5ecf58983c317d58ba`. The excerpt’s SHA-256 is `2a34f5047af918562bb5820e03fbcb13a24f8046d78e295c4e82a5e508cb5dd7`. Whole lines were selected without editing: UTC timestamp, Lean version, workspace pin, source digest, module replay line, all 14 declaration reports, axiom-check total and final pass. Machine-local cache paths and shell traces were omitted. The source `lean/DZTeardown/Dichotomy.lean` and compiled module independently matched their logged SHA-256 values `696229b40daeba4df7bc2cedf5c1c16523846dae9b7cd206c1c0289157f80c08` and `988f54d43a1505bc1fa8c593b9751dd8f9552177c9ba63ca7c69cf74cae598b6`. This run concerns the auxiliary finite-codimension theorem. It supplies no new verification of the submitted tower or its numerical radius.
