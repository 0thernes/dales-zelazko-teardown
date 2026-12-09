# Standard applicability

Which of the 90 items of the Build Standard for LLMs v1.2.0 (docs/build-standard.md) apply to this repository, their status on 2026-12-08, the evidence the standard asks for, and what remains. Written by the scaffolding session; repo.yaml holds the same statuses in machine-readable form.

Status words: done = the item's done-when check was run and passed; partial = the artifact exists, but part of the check is unmet or has not been run; todo = not started or only a skeleton; n/a = the item's applies-when condition does not hold here (reason given). Nothing was built or run by the scaffolding session: no Lean, Lake, leanchecker, just, git or replay run, so no item that needs a run is marked done.

Totals: 1 done, 34 partial, 29 todo, 26 n/a. Core tier (38 items): 12 partial, 18 todo, 8 n/a. "Min" marks the 19 items of the minimum core set, to be finished before anything else.

Flags in repo.yaml that decide applicability: public true (planned: the repository is private and unreleased until the owner approves publication), formal true, experimental true, numeric true; ui, visual, native, ai, personal_data, service, deployed, api, perf, concurrent, ml and package false.

## Part A: Repo fundamentals

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| A01 | README with a one-line purpose | core | yes | yes (always) | partial | README.md | Fill the TODO lines from real runs; run every README command from a clean clone. |
| A02 | Badge ribbon | recommended | | yes (public repos; publication planned) | todo | Badge row; badge URLs return 200 | Add badges after publication and a first CI run. |
| A03 | Quickstart that works from a clean clone | core | yes | yes (always) | todo | Quickstart section; transcript or CI smoke log | Run `just setup` and `just test` verbatim in a clean environment; paste the real output. |
| A04 | Usage examples | core | | yes (always) | todo | Usage section; examples test run log | Real outputs for a common, an advanced and a failure path. |
| A05 | Demo media | recommended | | no: no UI, CLI demo or visualization; output is text logs | n/a | docs/media/ plus the generating command | None. |
| A06 | LICENSE | core | yes | yes (always) | partial | LICENSE; manifest license field | Owner decides whether LICENSE gets a copyright holder line (no company exists). |
| A07 | CHANGELOG | core | yes | yes (always) | partial | CHANGELOG.md | Write the 0.1.0 entries and date when the v0.1.0 tag is made. |
| A08 | Semantic version, tags and a single version source | core | yes | yes (always) | partial | VERSION or manifest; git tag list; version-consistency test | Make the plain annotated tag v0.1.0 (`just release 0.1.0`); run the audit's version check. |
| A09 | Automated tests that pass | core | yes | yes (always) | todo | Test command output with pass count | Run `just test`, one Lean process at a time, and keep the output. |
| A10 | Informational CI | core | yes | yes (always) | partial | ci.yml; latest run URL; branch protection API shows none | Needs a GitHub remote and a first run; confirm that no branch protection exists. |
| A11 | Releases | recommended | | yes (research artifacts people will download) | todo | Release page URL; SHA256SUMS | First release after publication; decide the release files (TODO in release.yml). |
| A12 | .gitignore | core | yes | yes (always) | partial | .gitignore; clean git status after build | Run build and test, then confirm that git status shows no generated files. |
| A13 | .gitattributes and .editorconfig | recommended | | yes (always) | partial | .gitattributes; .editorconfig; `git ls-files --eol` output | Run `git ls-files --eol` after the first commit; CRLF is expected only under the -text paths. |
| A14 | CONTRIBUTING guide | recommended | | yes (public) | partial | CONTRIBUTING.md | Run its commands from a clean clone. |
| A15 | CODE_OF_CONDUCT | recommended | | yes (public, with outside interaction) | partial | CODE_OF_CONDUCT.md | Confirm the contact method on https://github.com/0thernes. |
| A16 | SECURITY.md | core | | yes (public) | partial | SECURITY.md; repo setting screenshot or API output | Enable private vulnerability reporting after publication; state the acknowledgement time. |
| A17 | SUPPORT.md | recommended | | yes (public) | partial | SUPPORT.md | Check the links after publication. |
| A18 | Issue templates | recommended | | yes (public) | partial | .github/ISSUE_TEMPLATE/* | Check that the forms render after publication. |
| A19 | About description and topics | core | | yes (public) | todo | Repo metadata JSON | Set the description and at least 5 topics after publication, with the owner's approval. |
| A20 | docs/ folder | recommended | | yes (more than a single small script) | todo | docs/ tree | Write docs/architecture.md with a diagram; check the README's docs links. |
| A21 | Architecture Decision Records | recommended | | yes (non-obvious choices: verbatim upstream, pins) | partial | docs/adr/*.md | Owner accepts or amends ADR 0002 and confirms 0001. |
| A22 | CITATION.cff | advanced | | yes (research people may cite) | partial | CITATION.cff; validation output | Run `cffconvert --validate -i CITATION.cff`; add repository-code, DOI and SWHID when they exist. |
| A23 | Clean history and correct identity | core | | yes (always) | todo | `git log --format='%an <%ae> %s'` | Check author identity and that all work is on main. |
| A24 | No secrets, build output or huge files committed | core | yes | yes (always) | todo | Secret scan report; largest-files listing | Run gitleaks over the full history and list the largest tracked files (none over 5 MB). |
| A25 | Cross-platform CI | recommended | | yes (developed on Windows, CI on Linux) | partial | CI matrix run URL | First runs on Linux and Windows; list tested and untested OSes in the README. |
| A26 | Social preview image | recommended | | yes (public) | todo | docs/media/social-preview.png | Create the image after publication. |
| A27 | Pages demo or docs site | advanced | | yes (results to browse) | todo | Pages URL; deploy workflow run | Optional: a results page or Lean blueprint. |
| A28 | Package manifest | recommended | | no: not a library or tool that others install | n/a | Manifest; built package | None. |
| A29 | ROADMAP.md | recommended | | yes (the project keeps evolving) | partial | ROADMAP.md | Owner confirms or replaces Now and Next. |
| A30 | Labels for the finding classes | recommended | | yes (issue tracker after publication) | partial | Label list output | Create the labels from .github/labels.tsv after publication. |
| A31 | Task runner with one-word commands | core | yes | yes (always) | partial | justfile; recipe list output | Install just; run `just` with no arguments and the setup, test and reproduce recipes. |
| A32 | Agent entry points | core | yes | yes (always) | partial | AGENTS.md; CLAUDE.md; GEMINI.md; .mdc; llms.txt; llms-full.txt | Run the commands AGENTS.md lists; rerun `just llms` after every AGENTS.md change. |
| A33 | Environment and configuration documented | core | | yes (configured by pin files) | todo | .env.example; docs/configuration.md | Write docs/configuration.md: lean/lean-toolchain, lean/lakefile.toml, lean/lake-manifest.json, requirements.txt. |
| A34 | Observability basics | recommended | | no: not a service, long-running job or deployed app | n/a | Sample logs; health output | None. |
| A35 | Data, migrations, backups and an offsite repo mirror | recommended | | yes (the repo mirror applies always) | todo | Mirror or bundle location in docs/operations.md | Add a private remote named backup; write docs/operations.md with its location. |
| A36 | One-command deploy and rollback | recommended | | no: nothing is deployed | n/a | Recipes; deploy and rollback logs | None. |
| A37 | Performance budgets | advanced | | no: no speed claims, not performance-sensitive | n/a | Budget table; benchmark output | None. |
| A38 | Accessibility and internationalization | core | | locale part only: there is no UI | partial | Locale statement in README | Keep the locale line in the README. |
| A39 | Third-party licensing and attribution | recommended | | yes (copied upstream files, dependencies) | partial | THIRD_PARTY_NOTICES; license report | Obtain the upstream NOTICE; confirm the licences of the upstream records, the Lean toolchain and tectonic. |
| A40 | AI components pinned, evaluated and budgeted | core | | no: the project calls and ships no AI model | n/a | Model config; prompts/; evals; docs/ai.md; usage log | None here; AI use in producing the work is a disclosure matter (docs/paper-requirements.md). |
| A41 | Deprecation and upgrade path | advanced | | no: nothing others depend on | n/a | UPGRADING.md or CHANGELOG deprecations | None. |
| A42 | Maintenance status | recommended | | yes (public) | done | README status line | Update the line when the status changes. |
| A43 | examples/ directory | recommended | | no: not a library, API, framework or CLI | n/a | examples/; CI smoke log | None. |
| A44 | FAQ and glossary | recommended | | yes (domain-specific terms) | partial | docs/faq.md; docs/glossary.md | Answer at least 5 real questions; define every README term; decide the file-name case (see report). |
| A45 | Privacy and personal-data handling | core | | no: collects no personal data | n/a | docs/privacy.md; redaction test; deletion procedure | Decide whether the GitHub user names in the verbatim records in upstream/pr/ need a note. |

## Part B: Verification ladder

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| B01 | Reproducible build from a clean clone | core | yes | yes (always) | todo | Reproduce log with toolchain versions; result files | Run `just reproduce` on a clean clone; keep evidence/replay.log and evidence/axioms.log. |
| B02 | Pinned toolchains and lockfiles | core | yes | yes (always) | partial | Lockfiles; toolchain file; CI config | Pin CI actions by verified SHA and the elan installer; record the Python and tectonic versions. |
| B03 | Determinism checks | core | | yes (seeded randomness in experiments/) | todo | Determinism test; output hashes | Run the experiments twice with the same seeds and compare output hashes. |
| B04 | CLAIMS.md ledger | core | yes | yes (always) | todo | CLAIMS.md | Fill the ledger. |
| B05 | Falsifiable tests per claim | core | yes | yes (always) | todo | Claim tests; one recorded failing run per claim | A test per claim and one recorded failing run each. |
| B06 | Negative tests | core | yes | yes (always) | todo | Negative test cases | Commit the candidate negative tests listed in repo.yaml. |
| B07 | Regression test per fixed bug | core | yes | yes (always) | todo | Regression tests; CHANGELOG Fixed entries | Decide whether the replay failures logged in evidence/shared-workspace-runs/ get Fixed entries and checks. |
| B08 | Golden and snapshot tests | recommended | | yes (the axiom report is deterministic) | todo | tests/golden/ | Store the expected `#print axioms` lines and compare each run with them. |
| B09 | Contract and API tests | recommended | | no: no API, file format or protocol; the parsed axiom report falls under B08 | n/a | Contracts; results | None. |
| B10 | Property-based tests | core | | yes (non-trivial logic in experiments/) | todo | Property tests; case counts | Report case counts; at least 1,000 cases per core module. |
| B11 | Differential testing | recommended | | yes (two checkers; float versus exact arithmetic) | partial | Differential output | Run both checkers and keep the output; optionally an independent kernel. |
| B12 | Reference implementation as test oracle | recommended | | no: no optimized, native or concurrent code | n/a | reference/; tests | None. |
| B13 | Mutation testing | recommended | | yes | todo | Mutation report | Break the statement or a check on purpose and record that the tests fail. |
| B14 | Metamorphic testing | advanced | | no: the kernel and exact arithmetic are the oracles | n/a | Metamorphic tests | None. |
| B15 | Fuzzing | recommended | | no: the untrusted input is Lean source, checked by the kernel | n/a | Harnesses; corpus; log | None. |
| B16 | Sanitizers and runtime checkers | core | | no: no native or unsafe code | n/a | Sanitizer log | None. |
| B17 | Static analysis and linters, report-only | recommended | | yes (always) | partial | Lint output | Run `just lint`; consider the Mathlib linters (playbook section 1, step 7). |
| B18 | Strict type checking | recommended | | yes (Lean; Python) | partial | Type check output | Decide on a mypy configuration for experiments/. |
| B19 | Concurrency and race testing | advanced | | no: no concurrent code | n/a | Race and stress logs | None. |
| B20 | Numeric and floating-point stability | advanced | | yes (floating point in experiments/) | partial | Numeric results; tolerance table | Write a tolerance table; run on a second platform and compare. |
| B21 | Failure injection | advanced | | yes (external downloads; untrusted input) | todo | Failure-injection tests | Add the candidate failure checks listed in repo.yaml. |
| B22 | Formal specification and proof | advanced | | yes (the claim is mathematical) | partial | Proofs directory; build log; statement of proven properties | State what is and is not proven; keep the build log; the deliberate `sorry` in the verbatim statement file conflicts with the done-when (see report). |
| B23 | Design model checking | advanced | | no: no distributed or protocol design | n/a | Model files; checker output | None. |
| B24 | Verified implementation language | advanced | | no: no executable critical component | n/a | Verified source; verifier output | None. |
| B25 | Bounded model checking of real code | advanced | | no: no native or systems code | n/a | Harnesses; output | None. |
| B26 | Honest benchmarks | core | | no: no speed, memory or efficiency claims | n/a | docs/benchmarks.md; raw data; hardware | None; `just bench` says so. |
| B27 | Performance tracking over time | advanced | | no: not performance-sensitive | n/a | History | None. |
| B28 | Controls and multiple seeds | core | | only if the seeded experiments are reported as results | todo | Per-seed results; script | Decide whether the paper reports the experiments; if so, commit per-seed raw data and a control. |
| B29 | Significance testing | core | | no: no statistical or comparative claims | n/a | Analysis; stats | Revisit if CLAIMS.md gains such a claim. |
| B30 | Effect sizes and confidence intervals | core | | no: no statistical or comparative claims | n/a | Effect sizes with CIs | Revisit if CLAIMS.md gains such a claim. |
| B31 | Multiple-comparison correction | recommended | | no: no statistical tests | n/a | Adjusted p table | None. |
| B32 | Pre-registration of hypotheses | advanced | | no: no experimental hypotheses | n/a | PREREGISTRATION.md; git timestamps | None. |
| B33 | ML evaluation on held-out data | core | | no: no ML models | n/a | Splits and hashes; eval report | None. |
| B34 | AI hallucination and regression evals | core | | no: calls and ships no generative AI | n/a | evals/; score history | None. |
| B35 | Security scanning, report-only | recommended | | yes (always; no SBOM: no distributed binaries) | partial | Scan reports; triage | First CI run; triage the reports. |
| B36 | Threat model | recommended | | yes (the build executes untrusted Lean code) | partial | docs/threat-model.md | Fill it; decide the file name (see report). |
| B37 | Release hashes and checksums | core | | yes (released artifacts) | partial | SHA256SUMS | First release. |
| B38 | Build provenance and attestations | recommended | | yes (released artifacts, published results) | partial | Attestation; verify output | Needs a public repository and a release. |
| B39 | Data checksums and dataset versioning | recommended | | yes (inputs and published results) | partial | Data manifest; verify output | Hash the published results (logs) in a manifest; decide its location (the audit expects data/MANIFEST.sha256). |
| B40 | Audit trail | recommended | | yes (always) | partial | docs/run-log.md or runs/*.jsonl | Start docs/run-log.md: date, commit, command, environment, results file, who ran it. |
| B41 | Limitations and real-vs-metaphor | core | yes | yes (always) | todo | README Limitations section | Fill LIMITATIONS.md and the README section. |
| B42 | What would prove us wrong | core | | yes (always) | todo | FALSIFICATION.md or CLAIMS.md column | Fill the Refuted if column for every headline claim. |
| B43 | Replication protocol | core | yes | yes (always) | todo | REPLICATION.md; second-machine run log | Fill REPLICATION.md and follow it on a second machine. |
| B44 | Independent replication | advanced | | yes (public scientific claims) | todo | Replication report links | Establish machine and operator of the runs in evidence/independent-replays/; link a report from the README. |
| B45 | Peer and red-team review | recommended | | yes (always) | todo | docs/reviews/*.md | Record reviews of each release in docs/reviews/ (playbook section 9 has a 10-pass protocol). |
