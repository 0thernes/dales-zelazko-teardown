# Independent kernel replay of the claimed disproof

Date of run: 2026-12-08 (UTC). Raw log: `evidence/shared-workspace-runs/replay.log`
(SHA-256 `52dc8881e47b3ace59eacb4e86305bca4d0ddc331922234a65a73c93b066c1d3`).

## Question

Does the Lean file submitted in pull request lefttosolve2/open-math-agents#227766 prove, under the
Lean 4 kernel, the negation of the Dales–Żelazko conjecture as a human would state it in Lean?

## Inputs (verbatim, never edited)

| File | SHA-256 |
| --- | --- |
| `lean/Upstream/DalesZelazkoDisproof.lean` (8,185 lines, 408,470 bytes) | `9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd` |
| `lean/OMAStatements/S_dales_zelazko_conjecture.lean` (the formal statement) | `4c93c815550614cafe139a02ba4c0b1849dd639af2ad44fb1d535c3ee276b498` |

The proof file's hash equals the hash recorded in the pull request and in the preprint.

## Pins

Lean `4.33.1` (commit `819816b2e0a3bf405af45ae5c7af2491d8f5bee6`), Lake `5.0.0-src+819816b`,
Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`. All nine package revisions in
`lean/lake-manifest.json` equal those of the platform checker's `formal-conjectures` checkout
(`9097e2f90e66d2f6244209cb1c07f7120d17ec53`); see `upstream/pr/formal-conjectures.lake-manifest.json`.
Platform of this run: Windows 11, x86-64.

## Method

1. `lake build OMAStatements Upstream`: compile the statement and the proof.
2. `lake env lean Audit/Replay.lean`: three guards, each proved by `OMA.disproof` alone.
   - Guard 1 is the platform's own guard, `¬ (type_of% @OMA.S_dales_zelazko_conjecture.main)`.
   - Guard 2 writes the conjecture out in full in our file, so the statement being negated is
     visible and does not depend on the upstream statement file:
     `¬ (∀ (A : Type) [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A],
        (∀ M : Ideal A, M.IsMaximal → M.FG) → Module.Finite ℂ A)`.
   - Guard 3 is the witness form: there exist `A : Type` with these instances such that every
     maximal left ideal is finitely generated and `A` is not finite-dimensional.
   Then `#print axioms` for `OMA.disproof` and both of our restatements.
3. `lake env leanchecker Upstream.DalesZelazkoDisproof`: replay every declaration of the compiled
   module through the kernel again, independently of the elaborator.

We did not run the upstream shell scripts.

## Result

| Step | Outcome |
| --- | --- |
| Build of the statement | success; one expected warning: `declaration uses sorry` (the statement file states the open problem with `sorry` as its proof) |
| Build of the proof (84 s) | success, no errors, no warnings |
| Guards 1 to 3 (36 s) | success |
| Axioms of `OMA.disproof` | `[propext, Classical.choice, Quot.sound]` |
| Axioms of `DZTeardown.Replay.not_dalesZelazko` | `[propext, Classical.choice, Quot.sound]` |
| Axioms of `DZTeardown.Replay.exists_counterexample` | `[propext, Classical.choice, Quot.sound]` |
| `leanchecker` (1 min 49 s) | exit code 0 |

**Verdict.** The claimed disproof is confirmed at the kernel level on an independent machine:
the Dales–Żelazko conjecture, in the formal statement above, is false.

## Static inspection of the proof file

Before compiling it we scanned the file for anything that could run code during elaboration or
weaken the kernel check. Counts: `sorry` 0, `axiom` 0, `native_decide` 0, `unsafe`/`extern`/
`implemented_by` 0, `macro`/`elab`/`syntax`/`#eval`/`run_cmd`/`initialize` 0, `set_option` 0,
`attribute` 0. The string `admit` occurs once, inside the English word "admits" in a comment
(line 5988). Imports: `OMAStatements.S_dales_zelazko_conjecture` and `Mathlib` only.

## Earlier attempts (kept for honesty)

- `replay-attempt1-missing-root-modules.log`: our own workspace lacked the two root module files
  `OMAStatements.lean` and `Upstream.lean`; Lake reported "bad imports". Not a defect of the
  upstream file.
- `replay-attempt2-out-of-memory.log`: several Lean processes were running at once (auditing
  agents had started their own builds) and Windows hit its commit limit
  (`failed to read file ... .olean`, exit code `0xC000012D`). Rerun with one process at a time.

Both logs are redacted: in three file paths (one in the first log, two in the second) the local
Windows user name was replaced by `<user>` on 2026-12-09 (UTC). Nothing else changed. SHA-256
before and after:

| Log | Before | After |
|---|---|---|
| attempt 1 | `87b1e9e21e11a072197db49a641e31c5a2954f35d07de3f14e61a935e521839a` | `6d3bebf21c0f7607be2578e6066683041e79ca217c841f7e41ef122c038b0975` |
| attempt 2 | `ef1a1baaf31c5a571e613af6d898bb6a3583eb2e9991cdfbbbb085ad6e7ebecb` | `2636d65ea8ae656464cb789b3ae3832c653f131f6d4bc1489be19a730c103881` |

## Corroboration on a second operating system

Separate AI sessions of the same owner replayed the submitted proof, and compiled the version of commit
`3a0d729` of our `lean/DZTeardown/Dichotomy.lean` (SHA-256 `696229b4…0c08`; the file has changed since),
under WSL on the same computer with the same pinned toolchain, including `leanchecker` and an axiom audit;
both passed. Their records are copied unchanged, with provenance, in `evidence/same-owner-replays/`.
On 2026-12-09 CI replayed the current code on GitHub's Ubuntu runner with this repository's scripts
(commit `bce618b`, run 48307073773): the upstream replay, the axiom and statement checks and `leanchecker`
on our four modules all passed (`evidence/ci-linux-2026-12-09/`).

## What this replay does not show

- It uses the same kernel implementation (the official Lean 4 kernel, twice). It was not
  re-checked with an independent kernel such as nanoda or lean4lean.
- It trusts the pre-built Mathlib cache downloaded for the pinned commit; `leanchecker` was run on
  the upstream module, not with `--fresh` over all of Mathlib.
- It shows that the formal statement is refuted. That the formal statement faithfully expresses
  the published conjecture is a separate question, treated in `audit/REPORT.md`.
- It says nothing about the correctness of the informal preprint, which is audited separately.

## Final replay from a clean build

Date of run: 2026-12-09, 03:07 to 03:49 UTC, with `bash scripts/dev.sh reproduce` on commit `f6ad243`
with uncommitted documentation and evidence, on the same Windows 11 machine, which another session
was also using. The run deleted `lean/.lake/build` first, so the statement, the upstream proof and
our library were compiled from source against the prebuilt Mathlib cache, one Lean process at a
time. Raw logs: `evidence/replay.log` (SHA-256
`270cf8128076d9c2c9539524349bd9325f50f46c87af6ad99def849e0c7bd3e4`), `evidence/axioms.log` (SHA-256
`217631358e6c66bf3d136e0069b4fdf7103ce4ae1c9a52ff975fa8e23a485acc`), `evidence/negative-tests.log`
and `evidence/reproduce-console.log`.

| Step | Outcome |
| --- | --- |
| 1. SHA-256 of the two upstream files | `hash ok` for both |
| 2a. `lake build OMAStatements` | exit 0 in 596 s; one warning, `declaration uses sorry`, in the statement file (it states the open problem) |
| 2b. `lake build Upstream` | exit 0 in 185 s |
| 3. guards and axiom reports (`Audit/Replay.lean`) | exit 0 in 30 s; `OMA.disproof`, `Replay.not_dalesZelazko` and `Replay.exists_counterexample` each depend on `[propext, Classical.choice, Quot.sound]` |
| 4. `leanchecker Upstream.DalesZelazkoDisproof` | exit 0 in 53 s |
| `scripts/check_axioms.sh evidence/replay.log` | `RESULT: PASS`: 3 reports checked, no forbidden token in the code of our 8 Lean files |
| our library (`just axioms`) | every Lean target built one at a time; 41 axiom reports, `RESULT: PASS`; the 35 statements equal `tests/golden/statements.txt` |

Step 0 of the replay warned that another Lean process was running. It was not one of this run:
the memory log of that run, which recorded Lean processes every 5 seconds, had 229 samples with one of
them and none with two (it is in git history at commit `e2eaba3`; the current
`evidence/memory-samples.log` is from the run of 05:09 UTC). That older sampler matched
"dales-zelazko-teardown" in any case, so it could also have counted a sibling workspace's processes;
the current one samples every Lean process on the machine and marks its owner. The longer build times than in the earlier run of
01:21 UTC (316 s and 76 s; `evidence/earlier-run-2026-12-09-0121/`) reflect the shared machine.

The replay log records `(tracked files differ from this commit)`. That marker appeared on every run
before 2026-12-09 05:00 UTC, because scripts/replay.sh emptied its own tracked log before it tested the
tree; since then it reports uncommitted changes in scripts/, lean/, tests/, experiments/,
requirements.txt and justfile only, read before the log is written. The scripts, tests and Lean sources it checked
are those of commit `f6ad243`, and are identified by their SHA-256: step 1 and the header of
`evidence/replay.log`, and the lines at the top of `evidence/axioms.log`, `evidence/script-tests.log`,
`evidence/experiments.log`, `evidence/negative-tests.log` and `evidence/mutation-tests.log`.

## Final runs (2026-12-09)

After the second hardening pass, `bash scripts/dev.sh reproduce` ran from a clean `lean/.lake/build`
twice on the Windows machine with commit `c923e3a` (no uncommitted changes in the code folders):

- 05:09 to 05:37 UTC, with `scripts/memory-sampler.ps1` sampling every Lean process on the machine:
  every step passed (26 negative checks, 34 of 34 mutants, `leanchecker` on our four modules in 20, 18,
  24 and 27 s, 41 axiom reports, `STATEMENTS: PASS` with 180 lines). The sampler took 122 samples,
  never two Lean processes at once; the largest commit was 8.94 GB (`Upstream/DalesZelazkoDisproof.lean`).
  This run's other logs were overwritten by the next run.
- 07:25 to 07:54 UTC, by another AI session of the same owner: every step passed; its logs are the ones
  in `evidence/` (replay steps 432, 80, 20 and 32 s; `leanchecker` on our modules 17, 18, 21 and 22 s).

CI then ran on GitHub's Ubuntu runner with commit `bce618b` (run 48307073773, 12:57 UTC): the replay
(13, 91, 5 and 19 s), 41 axiom reports, the statement check, `leanchecker` on our modules (5, 4, 5 and 6 s)
and the Python, script, negative and mutation tests all passed. Its logs are in
`evidence/ci-linux-2026-12-09/`.
