<!--
SKELETON written by the scaffolding session on 2026-12-08. Fill every TODO(coordinator) line from real runs only (hard rule R6).
Standard items and their exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

A01 README with a one-line purpose [core]
  How: Open README.md with the project name, a single sentence stating what it does and for whom, then status, quickstart,
  usage, results or screenshots, architecture pointer, limitations, license. Keep the top screen scannable; push depth into docs/.
  Done when: README.md exists at the repo root; its first non-heading sentence states what the project does; it links to
  quickstart, usage, license and limitations; every command in it runs as written from a clean clone.

A03 Quickstart that works from a clean clone [core]
  How: Write the shortest path: prerequisites with exact versions, clone, install, run, expected output. Provide it per OS
  where it differs. Test it in a clean container or fresh VM and paste the real expected output.
  Done when: Running the quickstart commands verbatim in a clean environment produces the documented expected output with
  zero undocumented steps.

A04 Usage examples [core]
  How: Document the main commands, flags, API calls or UI flows with copy-paste examples and their real outputs. Cover the
  common path, one advanced path and one failure path. Keep examples executable and test them.
  Done when: Each documented example runs and its shown output matches actual output; at least one error case is documented.

A38 Accessibility and internationalization [core] (no UI here, so only the locale part applies)
  Done when: If there is a UI, an automated scan reports zero serious or critical violations and a keyboard-only pass
  completes the main flow; user-facing strings are not hard-coded in logic and the README states the supported locales.

A42 Maintenance status [recommended]
  How: State the status in the README (badge or line) using a fixed vocabulary: experimental, active, maintenance-only, archived.
  Done when: README declares one status from the fixed vocabulary and it matches recent activity.

B41 Limitations and real-vs-metaphor [core]
  How: Add a Limitations section to the README: what is not tested, which platforms are untested, sample-size caveats, known
  bugs, and a table separating literal claims from metaphors or marketing language. Record corrections to past claims openly.
  Done when: README has a Limitations section listing at least the untested platforms, sample-size caveats and any
  metaphorical language; past corrections are recorded in the CHANGELOG.

B44 Independent replication [advanced]
  Done when: At least one replication report from a different machine and operator is linked from the README with its outcome.

From the owner's research playbook (docs/paper-requirements.md has the sources):
  - Gold Standard Release Checklist, item 4: "The exact `#print axioms` output of every headline theorem is pasted in the
    README and regenerated in CI (CI reports drift; it doesn't block)."
  - Section 5, item 6: "no 'breakthrough' or 'solves' unless the statement is fully kernel-checked and fidelity-audited."
  - Every number or claim below needs a row in CLAIMS.md with its evidence level.
-->

# dales-zelazko-teardown

Independent audit and kernel replay of a claimed counterexample to the Dales–Żelazko conjecture, with a formalized finiteness dichotomy that says exactly when the conjecture holds.

TODO(coordinator): say for whom (A01: "what it does and for whom").

[Quickstart](#quickstart) · [Usage](#usage) · [Results](#results) · [Limitations](#limitations) · [License](#license)

TODO(coordinator): badge row (CI, release, licence, status) once the repository is public and CI has run (A02).

Status: experimental. Locales: English only.

## Quickstart

TODO(coordinator): prerequisites with exact versions (elan and the toolchain in lean/lean-toolchain, Python, bash, optionally just and tectonic), the memory needed for one Lean process that imports Mathlib, and the platforms tried.

TODO(coordinator): run these verbatim in a clean clone, then replace this line with the commands and their real output: `just setup` (or `bash scripts/dev.sh setup`), then `just test` (or `bash scripts/dev.sh test`).

## Usage

TODO(coordinator): the main commands with real outputs: `just test`, `just axioms`, `just reproduce`, `just paper`; one advanced path; one failure path (for example the hash mismatch message of scripts/replay.sh).

## Results

TODO(coordinator): the headline results, each with its CLAIMS.md id and evidence level. Paste the exact `#print axioms` lines from evidence/replay.log and evidence/axioms.log of a real run; never paraphrase them.

## AI use

TODO(coordinator): the owner's AI-contribution statement and CRediT roles (template and requirements in docs/paper-requirements.md).

## How it works

TODO(coordinator): one paragraph and a pointer to docs/architecture.md (not written yet) and to the decision records in [docs/adr/](docs/adr/).

## Verification

TODO(coordinator): what scripts/replay.sh and scripts/check_axioms.sh check, the outcome of the latest real run with its date and commit, and links to replications (B44).

## Limitations

TODO(coordinator): the untested platforms, sample-size caveats and any metaphorical language, and a link to [LIMITATIONS.md](LIMITATIONS.md).

## For AI agents

Read [AGENTS.md](AGENTS.md) first.

## Contributing, security and support

[CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md) · [SUPPORT.md](SUPPORT.md) · [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)

## Citation

[CITATION.cff](CITATION.cff). TODO(coordinator): add the DOI and SWHID once they exist.

## License

Code: Apache-2.0 ([LICENSE](LICENSE)). Text, paper and documentation: CC BY 4.0 ([LICENSE-docs](LICENSE-docs)). Verbatim third-party files keep their own licences: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
