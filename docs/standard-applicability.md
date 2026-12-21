# Standard applicability

The table covers the 90 items in [Build Standard 1.2.0](build-standard.md). The release, publication and numerical rows were reviewed on 20 December 2026. The other rows retain their earlier evidence dates. See [release verification](release-verification.md) and [build history](run-log.md).

**Done** means the specified check passed with recorded evidence. **Partial** means a check or part of its scope remains outstanding. **Todo** means work has not started or only a template exists. **N/a** marks an item outside this project. A successful hosted workflow alone cannot establish the underlying mathematical results.

The full assessment (90) has 19 done, 44 partial, 4 todo, 23 n/a. The core tier (38) has 11 done, 20 partial, 7 n/a. The minimum set (19) has 5 done, 14 partial.

The applicable project flags in [repo.yaml](../repo.yaml) are public, personal_data, api, numeric, experimental, formal. The API flag includes parsing Lean reports and checksum output.

## Part A: Repo fundamentals

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| A01 | README with a one-line purpose | core | yes | yes (always) | partial | README.md | The release and its verification procedure are linked. A transcript of every quickstart command from a clean clone is still needed. |
| A02 | Badge ribbon | recommended | | yes (public repository) | done | Badge row; badge URLs return 200 | The GitHub workflow badge for main and Zenodo DOI badge for v0.1.2 both served the expected values with HTTP 200 on 20 December. CI is informational. |
| A03 | Quickstart that works from a clean clone | core | yes | yes (always) | partial | Quickstart section; transcript or CI smoke log | Run the Quickstart verbatim in a clean environment and paste its output. |
| A04 | Usage examples | core | | yes (always) | partial | Usage section; examples test run log | Record a real failing run of a dev.sh command, for example a broken target in a temporary copy. |
| A05 | Demo media | recommended | | no: no UI, CLI demo or visualization; output is text logs | n/a | docs/media/ plus the generating command | None. |
| A06 | LICENSE | core | yes | yes (always) | partial | LICENSE, LICENSE-MIT, LICENSE-docs; SPDX ids in CITATION.cff, codemeta.json, .zenodo.json | Code MIT OR Apache-2.0, text CC BY 4.0, by the owner's decision of 2026-12-09. GitHub detects only apache-2.0; lean/lakefile.toml has no license field (see A28). |
| A07 | CHANGELOG | core | yes | yes (always) | done | CHANGELOG.md | The changelog lists Unreleased and releases 0.1.2, 0.1.1 and 0.1.0. The newest version matches VERSION and the tag. |
| A08 | Semantic version, tags and a single version source | core | yes | yes (always) | done | VERSION or manifest; git tag list; version-consistency test | The edition check matched VERSION, CodeMeta, CFF, changelog and the annotated v0.1.2 tag. Six negative controls passed. |
| A09 | Automated tests that pass | core | yes | yes (always) | partial | Test command output with pass count | Historical Linux and Windows test logs are available. A verbatim clean-clone Quickstart record is still missing. |
| A10 | Informational CI | core | yes | yes (always) | partial | ci.yml; runs 48306481098 and 48307073773 (2026-12-09, every job success); evidence/ci-linux-2026-12-09/ | Check with the API that main has no branch protection. |
| A11 | Releases | recommended | | yes (research artifacts people will download) | done | Release page URL; SHA256SUMS | The published v0.1.2 notes match the changelog plus verification instructions. Both source archives match SHA256SUMS. All three digests agree with GitHub. |
| A12 | .gitignore | core | yes | yes (always) | done | .gitignore; clean git status after build | None. `git status --ignored` after the 2026-12-09 build and test run: lean/.lake/, paper/build/ and experiments/__pycache__/ ignored; only hand-written docs and the run's evidence logs, which are committed on purpose, were untracked. |
| A13 | .gitattributes and .editorconfig | recommended | | yes (always) | partial | .gitattributes; .editorconfig; `git ls-files --eol` output | evidence/experiments.log is mixed (12 CRLF lines from Python on Windows, 7 LF), as evidence/reproduce-console.log will be once committed. Decide whether scripts/dev.sh should strip the CR before writing logs; evidence/ is -text so that logs stay byte-exact. |
| A14 | CONTRIBUTING guide | recommended | | yes (public) | partial | CONTRIBUTING.md | Run its commands as written (`just build`, `just lint`) and keep the output. |
| A15 | CODE_OF_CONDUCT | recommended | | yes (public, with outside interaction) | partial | CODE_OF_CONDUCT.md | Owner chooses and tests a contact method; no email address may be written in the repository. |
| A16 | SECURITY.md | core | | yes (public) | partial | SECURITY.md; repo setting screenshot or API output | Private vulnerability reporting was enabled in the GitHub API response on 20 December 2026. No report was submitted and no acknowledgement deadline is promised. |
| A17 | SUPPORT.md | recommended | | yes (public) | partial | SUPPORT.md | The public issue tracker is enabled. Rendering and submission of individual forms remain untested. |
| A18 | Issue templates | recommended | | yes (public) | partial | .github/ISSUE_TEMPLATE/* | Issue templates are tracked. Check rendering separately. This project uses direct commits. |
| A19 | About description and topics | core | | yes (public) | done | gh repo view (description, topics) | None. Set with gh repo edit on 2026-12-11. |
| A20 | docs/ folder | recommended | | yes (more than a single small script) | done | docs/ tree | None. The README links architecture, configuration, run log, threat model, FAQ and glossary (checked 2026-12-11). |
| A21 | Architecture Decision Records | recommended | | yes (non-obvious choices: verbatim upstream, pins) | partial | docs/adr/*.md | Owner accepts or amends ADRs 0001 and 0002 (both proposed); add an ADR for building one Lake target, and so running one Lean process, at a time. |
| A22 | CITATION.cff | advanced | | yes (research people may cite) | partial | CITATION.cff; validation output | Version 0.1.2, ORCID, repository URL, concept DOI, two version DOIs and the earlier snapshot are recorded. A cffconvert run remains outstanding. |
| A23 | Clean history and correct identity | core | | yes (always) | done | `git log --format='%an <%ae> %s'` | The owner maintains the direct main history. The three annotated release tags are v0.1.0, v0.1.1 and v0.1.2. |
| A24 | No secrets, build output or huge files committed | core | yes | yes (always) | partial | Secret scan report; largest-files listing | The original history review was dated 9 December. CI scanning is separate from a fresh full-history audit. See B35. |
| A25 | Cross-platform CI | recommended | | yes (developed on Windows, CI on Linux) | partial | CI run 48307073773; evidence/ci-linux-2026-12-09/ | The Linux jobs passed on 2026-12-09. The Windows job runs on manual dispatch only and has not run; macOS untested. |
| A26 | Social preview image | recommended | | yes (public) | todo | docs/media/social-preview.png | No project-specific social preview is recorded here. |
| A27 | Pages demo or docs site | advanced | | yes (results to browse) | todo | Pages URL; deploy workflow run | Optional: a results page or Lean blueprint. |
| A28 | Package manifest | recommended | | no: not a library or tool that others install | n/a | Manifest; built package | None. |
| A29 | ROADMAP.md | recommended | | yes (the project keeps evolving) | partial | ROADMAP.md | The roadmap separates completed archives from proposed verification tasks. Future dates and outside reviews remain uncommitted. |
| A30 | Labels for the finding classes | recommended | | yes (public issue tracker) | partial | Label list output | The local taxonomy is defined. The GitHub label set checked on 20 December did not cover all ten names and descriptions. |
| A31 | Task runner with one-word commands | core | yes | yes (always) | partial | justfile; recipe list output | Install just; run `just` with no arguments and the setup, test and reproduce recipes. `bash scripts/dev.sh reproduce` (setup of Lean and Python, test, axioms) exited 0 on 2026-12-09. |
| A32 | Agent entry points | core | yes | yes (always) | partial | AGENTS.md; CLAUDE.md; GEMINI.md; .mdc; llms.txt; llms-full.txt | Install just and run the AGENTS.md commands that have no recorded run (build, lint, bench, paper, release). On 2026-12-09 llms-full.txt matched AGENTS.md and docs/build-standard.md byte for byte, and the llms.txt links resolved. |
| A33 | Environment and configuration documented | core | | yes (configured by pin files and two optional variables) | partial | .env.example; docs/configuration.md | Add .env.example with PYTHON and AXIOMS_LOG and the line `!.env.example` after `.env.*` in .gitignore, or record the owner's decision not to. |
| A34 | Observability basics | recommended | | no: not a service, long-running job or deployed app | n/a | Sample logs; health output | None. |
| A35 | Data, migrations, backups and an offsite repo mirror | recommended | | yes (the repo mirror applies always) | partial | Mirror or bundle location in docs/operations.md | The independent Zenodo ZIP matches the release files. The earlier Software Heritage snapshot has a different scope. A full Git history restoration remains untested. |
| A36 | One-command deploy and rollback | recommended | | no: nothing is deployed | n/a | Recipes; deploy and rollback logs | None. |
| A37 | Performance budgets | advanced | | no: no speed claims, not performance-sensitive | n/a | Budget table; benchmark output | None. |
| A38 | Accessibility and internationalization | core | | locale part only: there is no UI | partial | Locale statement in README | The README states English only. Decide whether the scripts' English messages need a message catalog or are accepted in the code. |
| A39 | Third-party licensing and attribution | recommended | | yes (copied upstream files, dependencies) | partial | THIRD_PARTY_NOTICES.md | No generated licence report. The four upstream PR records have no known licence and are kept as quoted records with their source (owner's decision of 2026-12-09). |
| A40 | AI components pinned, evaluated and budgeted | core | | no: the project calls and ships no AI model | n/a | Model config; prompts/; evals; docs/ai.md; usage log | None here; AI use in producing the work is a disclosure matter (docs/paper-requirements.md). |
| A41 | Deprecation and upgrade path | advanced | | no: nothing others depend on | n/a | UPGRADING.md or CHANGELOG deprecations | None. |
| A42 | Maintenance status | recommended | | yes (public) | done | README status line | The README identifies experimental status and links v0.1.2. Revisit when the maintenance status changes. |
| A43 | examples/ directory | recommended | | no: not a library, API, framework or CLI | n/a | examples/; CI smoke log | None. |
| A44 | FAQ and glossary | recommended | | yes (domain-specific terms) | done | docs/faq.md; docs/glossary.md | None; add a row when the README gains a term. |
| A45 | Privacy and personal-data handling | core | | yes (stores public third-party data and the owner's name, ORCID and commit email) | partial | docs/privacy.md | No redaction test and no deletion procedure beyond the request route in docs/privacy.md. |

## Part B: Verification ladder

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| B01 | Reproducible build from a clean clone | core | yes | yes (always) | partial | Reproduce log with toolchain versions; result files | Run `just reproduce` on a fresh clone in a clean environment. |
| B02 | Pinned toolchains and lockfiles | core | yes | yes (always) | partial | Lockfiles; toolchain file; CI config | Lean, Mathlib and NumPy are pinned. CI checks the Elan 4.5.0 release archives by SHA-256 on Linux and Windows. Actions use full commit hashes. Python patch versions, runner images, just in release.yml and Tectonic remain outside this check. |
| B03 | Determinism checks | core | | yes (seeded randomness in experiments/) | done | Determinism test; output hashes | None. |
| B04 | CLAIMS.md ledger | core | yes | yes (always) | partial | CLAIMS.md | Add rows for the README claims that have none, and give C4 and C15 a command or mark them review only. |
| B05 | Falsifiable tests per claim | core | yes | yes (always) | partial | Claim tests; one recorded failing run per claim | Give every claim a test and a recorded failing run, or mark it unverified. |
| B06 | Negative tests | core | yes | yes (always) | partial | Negative test cases | Add rejection tests for the arguments of scripts/audit-repo.sh, scripts/render_pdf_pages.py and scripts/memory-sampler.ps1. |
| B07 | Regression test per fixed bug | core | yes | yes (always) | done | Regression tests; CHANGELOG Fixed entries | None; give every future Fixed entry a named regression test. The five current ones passed on 2026-12-09. |
| B08 | Golden and snapshot tests | recommended | | yes (the axiom report is deterministic) | done | tests/golden/ | None; change the golden file only in a commit that explains the change. |
| B09 | Contract and API tests | recommended | | yes (consumes Lean's #print axioms and #check output and sha256sum lines) | partial | tests/check_axioms/, tests/test_statements.sh | No written contract for the formats; tested only against recorded fixtures. |
| B10 | Property-based tests | core | | yes (non-trivial logic in experiments/) | done | Property tests; case counts | The core numerical module passed 1,200 coordinate cases and 1,200 rational cases. Fixed regressions cover redundant generators and integer pivots. |
| B11 | Differential testing | recommended | | yes (two checkers; float versus exact arithmetic) | done | Differential output | Word enumeration and rational elimination each agreed with the numerical model in 1,200 generated examples. This tests the finite model only. |
| B12 | Reference implementation as test oracle | recommended | | no: no optimized, native or concurrent code | n/a | reference/; tests | None. |
| B13 | Mutation testing | recommended | | yes | partial | Mutation report | Add mutants of the Lean sources, or run a mutation tool over experiments/ and scripts/, and explain every survivor. |
| B14 | Metamorphic testing | advanced | | no: the kernel and exact arithmetic are the oracles | n/a | Metamorphic tests | None. |
| B15 | Fuzzing | recommended | | yes (scripts parse log and hash files; the build runs untrusted upstream Lean code) | todo | Harnesses; corpus; log | No fuzzing harness; the crafted fixtures of scripts/negative-tests.sh are not one. |
| B16 | Sanitizers and runtime checkers | core | | no: no native or unsafe code | n/a | Sanitizer log | None. |
| B17 | Static analysis and linters, report-only | recommended | | yes (always) | partial | Lint output | Run `just lint` and keep its output with the finding count; install shellcheck; consider the Mathlib linters (playbook section 1, step 7). |
| B18 | Strict type checking | recommended | | yes (Lean; Python) | partial | Type check output | Decide on a strict mypy configuration for experiments/ and record its error count. |
| B19 | Concurrency and race testing | advanced | | no: no concurrent code | n/a | Race and stress logs | None. |
| B20 | Numeric and floating-point stability | advanced | | yes (floating point in experiments/) | partial | Numeric results; tolerance table | Windows passed fixed tests and generated comparisons. The review explains tolerances and limits. Cross-platform results on the revised model still need confirmation. |
| B21 | Failure injection | advanced | | yes (external downloads; untrusted input) | partial | Failure-injection tests | Add tests for a missing toolchain, a failed Mathlib cache download and a missing Python. tests/test_replay.sh already injects a changed upstream file, a missing hash entry and a failed build. |
| B22 | Formal specification and proof | advanced | | yes (the claim is mathematical) | partial | Proofs directory; build log; statement of proven properties | The verbatim statement file's deliberate `sorry` (the conjecture as posed) conflicts with "no unproven placeholders"; the owner decides how to report it. Our own sources have none, and README, CLAIMS.md and LIMITATIONS.md state what is proven. |
| B23 | Design model checking | advanced | | no: no distributed or protocol design | n/a | Model files; checker output | None. |
| B24 | Verified implementation language | advanced | | no: no executable critical component | n/a | Verified source; verifier output | None. |
| B25 | Bounded model checking of real code | advanced | | no: no native or systems code | n/a | Harnesses; output | None. |
| B26 | Honest benchmarks | core | | no: no performance claims; the memory, disk and time figures are logged observations, stated as resource needs | n/a | evidence/memory-samples.log, evidence/machine.log | None. |
| B27 | Performance tracking over time | advanced | | no: not performance-sensitive | n/a | History | None. |
| B28 | Controls and multiple seeds | core | | yes: CLAIMS.md reports values observed in the seeded checks (C8, C9) | partial | Per-seed results; script | Decide whether the seeded checks are results. If so, write per-seed values and run the control on five seeds (it uses one); if not, mark B28 n/a, since no claim rests on them. |
| B29 | Significance testing | core | | no: no statistical or comparative claims | n/a | Analysis; stats | Revisit if CLAIMS.md gains such a claim. |
| B30 | Effect sizes and confidence intervals | core | | no: no statistical or comparative claims | n/a | Effect sizes with CIs | Revisit if CLAIMS.md gains such a claim. |
| B31 | Multiple-comparison correction | recommended | | no: no statistical tests | n/a | Adjusted p table | None. |
| B32 | Pre-registration of hypotheses | advanced | | no: no experimental hypotheses | n/a | PREREGISTRATION.md; git timestamps | None. |
| B33 | ML evaluation on held-out data | core | | no: no ML models | n/a | Splits and hashes; eval report | None. |
| B34 | AI hallucination and regression evals | core | | no: calls and ships no generative AI | n/a | evals/; score history | None. |
| B35 | Security scanning, report-only | recommended | | yes (always; no SBOM: no distributed binaries) | partial | CI run 48307073773 (gitleaks, osv-scanner, report-only) | Copy or triage the scan findings, which are in the run summary only. |
| B36 | Threat model | recommended | | yes (the build executes untrusted Lean code) | partial | docs/threat-model.md | Add a check, or record an accepted risk, for each open hole and gap listed in the threat model. |
| B37 | Release hashes and checksums | core | | yes (released artifacts) | done | SHA256SUMS | Both GitHub downloads matched SHA256SUMS. The GitHub tarball and ZIP and the separate Zenodo ZIP agreed on 194 file paths and contents. |
| B38 | Build provenance and attestations | recommended | | yes (released artifacts, published results) | done | release run 48307075491 (attestation step success) | GitHub CLI verified the two v0.1.2 source archives and SHA256SUMS against the tagged source commit and repository. The subjects trace to run 48682413073. |
| B39 | Data checksums and dataset versioning | recommended | | yes (inputs and published results) | partial | Data manifest; verify output | One manifest of every input and result file with a verify command; decide its location (the audit expects data/MANIFEST.sha256). |
| B40 | Audit trail | recommended | | yes (always) | partial | docs/run-log.md | Each kept run has time, command, machine, outcome, log and the commit its logs name; runs/*.jsonl is not used. |
| B41 | Limitations and real-vs-metaphor | core | yes | yes (always) | done | README Limitations section | None. |
| B42 | What would prove us wrong | core | | yes (always) | done | CLAIMS.md (Refuted if column; What would prove us wrong) | None. C1 to C23 each have a refutation condition; C19 covers the paper-proof half of Theorem B. |
| B43 | Replication protocol | core | yes | yes (always) | partial | REPLICATION.md; second-machine run log | Follow REPLICATION.md on a second machine and record the result. |
| B44 | Independent replication | advanced | | yes (public scientific claims) | todo | Replication report links | A replication by another person. The Linux records are CI (this repository's scripts on GitHub's runner) and other AI sessions of the same owner under WSL (evidence/same-owner-replays/). |
| B45 | Peer and red-team review | recommended | | yes (always) | partial | docs/reviews/*.md | Internal review of the finite model reproduced two errors. Independent human review and the full release review protocol remain open. |

## Where scripts/audit-repo.sh reads differently

The audit decides most items from file names and text patterns, and reads repo.yaml only for manual items and n/a declarations, so its PASS, PART and FAIL can differ from the statuses above. Differences seen on 2026-12-09:

- It passes many items that are partial here because a file or heading exists (for example A01, A09, B01, B43). B10 and B18 pass on unrelated words: "hypothesis" in evidence/mutation-tests.log and audit/results/; "pyright" inside "Copyright" in the headers of lean/DZTeardown/ and "tsc" inside the Lean name `restrictScalars`. B44 passes on the dated rows of the replication log in REPLICATION.md, none of which is an independent replication.
- In the earlier audit, A08 failed because the changelog lacked a 0.1.0 heading. B17 failed because the audit skipped scripts/dev.sh and ci.yml, which contain the lint command. The audit excluded A38 and B21 because the UI and service flags were false. It excluded B02 because it found no package manifest. The table above evaluates the actual toolchain files.
