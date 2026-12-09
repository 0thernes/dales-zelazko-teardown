# Standard applicability

Which of the 90 items of the Build Standard for LLMs v1.2.0 (docs/build-standard.md) apply to this repository, their status on 2026-12-09 (UTC), the evidence the standard asks for, and what remains. First written by the scaffolding session on 2026-12-08; updated on 2026-12-09 from the logs of the clean `scripts/dev.sh reproduce` runs (01:21 to 01:38 UTC, and the final one, 03:07 to 03:49 UTC; [run-log.md](run-log.md)). repo.yaml holds the same statuses in machine-readable form.

Status words: done = the item's done-when check was run and passed, with evidence in the repository; partial = the artifact exists, but part of the check is unmet or has not been run; todo = not started or only a skeleton; n/a = the item's applies-when condition does not hold here (reason given). The statuses rest on the logs of those runs and on read-only checks made for this update on 2026-12-09: `git log`, `git status --ignored`, `git ls-files --eol`, the sizes of tracked files and of the blobs in history, a link check of README.md and llms.txt, a comparison of llms-full.txt with its sources, and `bash scripts/audit-repo.sh`. The files whose SHA-256 the logs of the final run record equal those of commit f6ad243. No item that needs publication, a tag, a release, a CI run, a tool that is not installed (just, gitleaks, cffconvert, shellcheck) or an owner decision is marked done.

Totals: 9 done, 46 partial, 9 todo, 26 n/a. Core tier (38 items): 5 done, 23 partial, 2 todo, 8 n/a. "Min" marks the 19 items of the minimum core set, to be finished before anything else: 3 done, 16 partial.

Flags in repo.yaml that decide applicability: public true (planned: the repository is private and unreleased until the owner approves publication), formal true, experimental true, numeric true; ui, visual, native, ai, personal_data, service, deployed, api, perf, concurrent, ml and package false.

## Part A: Repo fundamentals

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| A01 | README with a one-line purpose | core | yes | yes (always) | partial | README.md | Run the README's commands from a clean clone with just installed. |
| A02 | Badge ribbon | recommended | | yes (public repos; publication planned) | todo | Badge row; badge URLs return 200 | Add badges after publication and a first CI run. |
| A03 | Quickstart that works from a clean clone | core | yes | yes (always) | partial | Quickstart section; transcript or CI smoke log | Run the Quickstart verbatim in a clean environment and paste its output. |
| A04 | Usage examples | core | | yes (always) | partial | Usage section; examples test run log | Record a real failing run of a dev.sh command, for example a broken target in a temporary copy. |
| A05 | Demo media | recommended | | no: no UI, CLI demo or visualization; output is text logs | n/a | docs/media/ plus the generating command | None. |
| A06 | LICENSE | core | yes | yes (always) | partial | LICENSE; manifest license field | Owner decides whether LICENSE gets a copyright holder line (no company exists) and which licence covers audit/ and evidence/ (open marker in LICENSE-docs). |
| A07 | CHANGELOG | core | yes | yes (always) | partial | CHANGELOG.md | At the first release, move the Unreleased entries under `## [0.1.0] - YYYY-MM-DD` and make the tag v0.1.0. |
| A08 | Semantic version, tags and a single version source | core | yes | yes (always) | partial | VERSION or manifest; git tag list; version-consistency test | Add the 0.1.0 CHANGELOG heading and the plain annotated tag v0.1.0 (`just release 0.1.0`); the audit's version check fails until then. |
| A09 | Automated tests that pass | core | yes | yes (always) | partial | Test command output with pass count | Run `just test` on a clean clone and in CI. |
| A10 | Informational CI | core | yes | yes (always) | partial | ci.yml; latest run URL; branch protection API shows none | Needs a GitHub remote and a first run; then confirm that no branch protection exists. |
| A11 | Releases | recommended | | yes (research artifacts people will download) | todo | Release page URL; SHA256SUMS | First release after publication; the owner decides the release files (open marker in release.yml). |
| A12 | .gitignore | core | yes | yes (always) | done | .gitignore; clean git status after build | None. `git status --ignored` after the 2026-12-09 build and test run: lean/.lake/, paper/build/ and experiments/__pycache__/ ignored; only hand-written docs and the run's evidence logs, which are committed on purpose, were untracked. |
| A13 | .gitattributes and .editorconfig | recommended | | yes (always) | partial | .gitattributes; .editorconfig; `git ls-files --eol` output | evidence/experiments.log is mixed (12 CRLF lines from Python on Windows, 7 LF), as evidence/reproduce-console.log will be once committed. Decide whether scripts/dev.sh should strip the CR before writing logs; evidence/ is -text so that logs stay byte-exact. |
| A14 | CONTRIBUTING guide | recommended | | yes (public) | partial | CONTRIBUTING.md | Run its commands as written (`just build`, `just lint`) and keep the output. |
| A15 | CODE_OF_CONDUCT | recommended | | yes (public, with outside interaction) | partial | CODE_OF_CONDUCT.md | Owner chooses and tests a contact method; no email address may be written in the repository. |
| A16 | SECURITY.md | core | | yes (public) | partial | SECURITY.md; repo setting screenshot or API output | Enable private vulnerability reporting after publication and check the link; the owner sets the acknowledgement time. |
| A17 | SUPPORT.md | recommended | | yes (public) | partial | SUPPORT.md | Check the issue-forms link after publication; the owner decides on Discussions. |
| A18 | Issue templates | recommended | | yes (public) | partial | .github/ISSUE_TEMPLATE/* | Check that the forms render after publication. The bug form's required dropdown lists all ten finding classes; there is no PR template. |
| A19 | About description and topics | core | | yes (public) | todo | Repo metadata JSON | Set the description and at least 5 topics after publication, with the owner's approval. |
| A20 | docs/ folder | recommended | | yes (more than a single small script) | done | docs/ tree | None. docs/architecture.md has a Mermaid flowchart, and the README's docs links (docs/adr/, docs/run-log.md) resolve. Optional: link architecture.md, configuration.md, faq.md and glossary.md from the README. |
| A21 | Architecture Decision Records | recommended | | yes (non-obvious choices: verbatim upstream, pins) | partial | docs/adr/*.md | Owner accepts or amends ADRs 0001 and 0002 (both proposed); add an ADR for building one Lake target, and so running one Lean process, at a time. |
| A22 | CITATION.cff | advanced | | yes (research people may cite) | partial | CITATION.cff; validation output | Run `cffconvert --validate -i CITATION.cff` and keep the output (the jsonschema check in its header left no log); add repository-code, DOI and SWHID when they exist. |
| A23 | Clean history and correct identity | core | | yes (always) | done | `git log --format='%an <%ae> %s'` | None. Every commit up to 41fd73a is on main, with the owner's git identity as author and committer and Claude as attributed co-author; check new commits the same way. |
| A24 | No secrets, build output or huge files committed | core | yes | yes (always) | partial | Secret scan report; largest-files listing | Run gitleaks over the full history (report-only) and keep the report. On 2026-12-09 the largest tracked file and the largest blob in history had 408,470 bytes, no build output was tracked, and a grep of the full history for the audit's six secret patterns found none. |
| A25 | Cross-platform CI | recommended | | yes (developed on Windows, CI on Linux) | partial | CI matrix run URL | First runs on Linux and Windows after publication. README and LIMITATIONS.md already list Windows 11 as tested, Linux by other agent sessions only and macOS as untested. |
| A26 | Social preview image | recommended | | yes (public) | todo | docs/media/social-preview.png | Create the image; upload it after publication. |
| A27 | Pages demo or docs site | advanced | | yes (results to browse) | todo | Pages URL; deploy workflow run | Optional: a results page or Lean blueprint. |
| A28 | Package manifest | recommended | | no: not a library or tool that others install | n/a | Manifest; built package | None. |
| A29 | ROADMAP.md | recommended | | yes (the project keeps evolving) | partial | ROADMAP.md | Owner confirms or replaces Now and Next; Now still lists filling CLAIMS.md, README.md and REPLICATION.md, which are filled. |
| A30 | Labels for the finding classes | recommended | | yes (issue tracker after publication) | partial | Label list output | Create the labels from .github/labels.tsv after publication. |
| A31 | Task runner with one-word commands | core | yes | yes (always) | partial | justfile; recipe list output | Install just; run `just` with no arguments and the setup, test and reproduce recipes. `bash scripts/dev.sh reproduce` (setup of Lean and Python, test, axioms) exited 0 on 2026-12-09. |
| A32 | Agent entry points | core | yes | yes (always) | partial | AGENTS.md; CLAUDE.md; GEMINI.md; .mdc; llms.txt; llms-full.txt | Install just and run the AGENTS.md commands that have no recorded run (build, lint, bench, paper, release). On 2026-12-09 llms-full.txt matched AGENTS.md and docs/build-standard.md byte for byte, and the llms.txt links resolved. |
| A33 | Environment and configuration documented | core | | yes (configured by pin files and two optional variables) | partial | .env.example; docs/configuration.md | Add .env.example with PYTHON and AXIOMS_LOG and the line `!.env.example` after `.env.*` in .gitignore, or record the owner's decision not to. |
| A34 | Observability basics | recommended | | no: not a service, long-running job or deployed app | n/a | Sample logs; health output | None. |
| A35 | Data, migrations, backups and an offsite repo mirror | recommended | | yes (the repo mirror applies always) | todo | Mirror or bundle location in docs/operations.md | Owner approves a private remote named backup, or a git bundle is kept on another drive; write docs/operations.md with its location. |
| A36 | One-command deploy and rollback | recommended | | no: nothing is deployed | n/a | Recipes; deploy and rollback logs | None. |
| A37 | Performance budgets | advanced | | no: no speed claims, not performance-sensitive | n/a | Budget table; benchmark output | None. |
| A38 | Accessibility and internationalization | core | | locale part only: there is no UI | partial | Locale statement in README | The README states English only. Decide whether the scripts' English messages need a message catalog or are accepted in the code. |
| A39 | Third-party licensing and attribution | recommended | | yes (copied upstream files, dependencies) | partial | THIRD_PARTY_NOTICES; license report | Owner decides how the four upstream records without a known licence are kept; optionally generate a licence report for the Python packages. The platform's NOTICE was read on 2026-12-09 and is reproduced. |
| A40 | AI components pinned, evaluated and budgeted | core | | no: the project calls and ships no AI model | n/a | Model config; prompts/; evals; docs/ai.md; usage log | None here; AI use in producing the work is a disclosure matter (docs/paper-requirements.md). |
| A41 | Deprecation and upgrade path | advanced | | no: nothing others depend on | n/a | UPGRADING.md or CHANGELOG deprecations | None. |
| A42 | Maintenance status | recommended | | yes (public) | done | README status line | Update the line when the status changes. |
| A43 | examples/ directory | recommended | | no: not a library, API, framework or CLI | n/a | examples/; CI smoke log | None. |
| A44 | FAQ and glossary | recommended | | yes (domain-specific terms) | done | docs/faq.md; docs/glossary.md | None; add a row when the README gains a term. |
| A45 | Privacy and personal-data handling | core | | no: collects no personal data | n/a | docs/privacy.md; redaction test; deletion procedure | Decide whether the GitHub user names in the verbatim records in upstream/pr/ need a note. |

## Part B: Verification ladder

| ID | Item | Tier | Min | Applies here? | Status | Evidence the standard asks for | What remains |
|---|---|---|---|---|---|---|---|
| B01 | Reproducible build from a clean clone | core | yes | yes (always) | partial | Reproduce log with toolchain versions; result files | Run `just reproduce` on a fresh clone in a clean environment. |
| B02 | Pinned toolchains and lockfiles | core | yes | yes (always) | partial | Lockfiles; toolchain file; CI config | Pin the elan binary in CI by hash (open markers in ci.yml), the Python patch version, the runner images and just in release.yml; record the tectonic version. Actions are pinned by commit SHA. |
| B03 | Determinism checks | core | | yes (seeded randomness in experiments/) | done | Determinism test; output hashes | None. |
| B04 | CLAIMS.md ledger | core | yes | yes (always) | partial | CLAIMS.md | Add rows for the README claims that have none, and give C4 and C15 a command or mark them review only. |
| B05 | Falsifiable tests per claim | core | yes | yes (always) | partial | Claim tests; one recorded failing run per claim | Give every claim a test and a recorded failing run, or mark it unverified. |
| B06 | Negative tests | core | yes | yes (always) | partial | Negative test cases | Add rejection tests for the arguments of scripts/audit-repo.sh, scripts/render_pdf_pages.py and scripts/memory-sampler.ps1. |
| B07 | Regression test per fixed bug | core | yes | yes (always) | done | Regression tests; CHANGELOG Fixed entries | None; give every future Fixed entry a named regression test. The five current ones passed on 2026-12-09. |
| B08 | Golden and snapshot tests | recommended | | yes (the axiom report is deterministic) | done | tests/golden/ | None; change the golden file only in a commit that explains the change. |
| B09 | Contract and API tests | recommended | | no: no public API, file format or protocol; the `#print axioms` format it reads is tested by scripts/negative-tests.sh | n/a | Contracts; results | None. |
| B10 | Property-based tests | core | | yes (non-trivial logic in experiments/) | todo | Property tests; case counts | Report case counts; at least 1,000 cases per core module, for example with Hypothesis. |
| B11 | Differential testing | recommended | | yes (two checkers; float versus exact arithmetic) | partial | Differential output | A differential test with at least 1,000 inputs (floating point versus exact arithmetic); optionally an independent kernel (nanoda, lean4lean). `lake build` and `leanchecker` both accepted the upstream module on 2026-12-09. |
| B12 | Reference implementation as test oracle | recommended | | no: no optimized, native or concurrent code | n/a | reference/; tests | None. |
| B13 | Mutation testing | recommended | | yes | partial | Mutation report | Add mutants of the Lean sources, or run a mutation tool over experiments/ and scripts/, and explain every survivor. |
| B14 | Metamorphic testing | advanced | | no: the kernel and exact arithmetic are the oracles | n/a | Metamorphic tests | None. |
| B15 | Fuzzing | recommended | | no: the untrusted input is Lean source, checked by the kernel | n/a | Harnesses; corpus; log | None. |
| B16 | Sanitizers and runtime checkers | core | | no: no native or unsafe code | n/a | Sanitizer log | None. |
| B17 | Static analysis and linters, report-only | recommended | | yes (always) | partial | Lint output | Run `just lint` and keep its output with the finding count; install shellcheck; consider the Mathlib linters (playbook section 1, step 7). |
| B18 | Strict type checking | recommended | | yes (Lean; Python) | partial | Type check output | Decide on a strict mypy configuration for experiments/ and record its error count. |
| B19 | Concurrency and race testing | advanced | | no: no concurrent code | n/a | Race and stress logs | None. |
| B20 | Numeric and floating-point stability | advanced | | yes (floating point in experiments/) | partial | Numeric results; tolerance table | Write a tolerance table with reasons; add edge-value tests; run the Python checks on a second platform (CI on Linux) and compare. |
| B21 | Failure injection | advanced | | yes (external downloads; untrusted input) | partial | Failure-injection tests | Add tests for a missing toolchain, a failed Mathlib cache download and a missing Python. tests/test_replay.sh already injects a changed upstream file, a missing hash entry and a failed build. |
| B22 | Formal specification and proof | advanced | | yes (the claim is mathematical) | partial | Proofs directory; build log; statement of proven properties | The verbatim statement file's deliberate `sorry` (the conjecture as posed) conflicts with "no unproven placeholders"; the owner decides how to report it. Our own sources have none, and README, CLAIMS.md and LIMITATIONS.md state what is proven. |
| B23 | Design model checking | advanced | | no: no distributed or protocol design | n/a | Model files; checker output | None. |
| B24 | Verified implementation language | advanced | | no: no executable critical component | n/a | Verified source; verifier output | None. |
| B25 | Bounded model checking of real code | advanced | | no: no native or systems code | n/a | Harnesses; output | None. |
| B26 | Honest benchmarks | core | | no: no speed, memory or efficiency claims | n/a | docs/benchmarks.md; raw data; hardware | None; `just bench` says so. |
| B27 | Performance tracking over time | advanced | | no: not performance-sensitive | n/a | History | None. |
| B28 | Controls and multiple seeds | core | | yes: CLAIMS.md reports values observed in the seeded checks (C8, C9) | partial | Per-seed results; script | Decide whether the seeded checks are results. If so, write per-seed values and run the control on five seeds (it uses one); if not, mark B28 n/a, since no claim rests on them. |
| B29 | Significance testing | core | | no: no statistical or comparative claims | n/a | Analysis; stats | Revisit if CLAIMS.md gains such a claim. |
| B30 | Effect sizes and confidence intervals | core | | no: no statistical or comparative claims | n/a | Effect sizes with CIs | Revisit if CLAIMS.md gains such a claim. |
| B31 | Multiple-comparison correction | recommended | | no: no statistical tests | n/a | Adjusted p table | None. |
| B32 | Pre-registration of hypotheses | advanced | | no: no experimental hypotheses | n/a | PREREGISTRATION.md; git timestamps | None. |
| B33 | ML evaluation on held-out data | core | | no: no ML models | n/a | Splits and hashes; eval report | None. |
| B34 | AI hallucination and regression evals | core | | no: calls and ships no generative AI | n/a | evals/; score history | None. |
| B35 | Security scanning, report-only | recommended | | yes (always; no SBOM: no distributed binaries) | partial | Scan reports; triage | First CI run; triage the gitleaks and osv-scanner reports (neither tool is installed locally). |
| B36 | Threat model | recommended | | yes (the build executes untrusted Lean code) | partial | docs/threat-model.md | Add a check, or record an accepted risk, for each open hole and gap listed in the threat model. |
| B37 | Release hashes and checksums | core | | yes (released artifacts) | partial | SHA256SUMS | First release. |
| B38 | Build provenance and attestations | recommended | | yes (released artifacts, published results) | partial | Attestation; verify output | Needs a public repository and a release. |
| B39 | Data checksums and dataset versioning | recommended | | yes (inputs and published results) | partial | Data manifest; verify output | One manifest of every input and result file with a verify command; decide its location (the audit expects data/MANIFEST.sha256). |
| B40 | Audit trail | recommended | | yes (always) | partial | docs/run-log.md or runs/*.jsonl | Add the commit to each docs/run-log.md row. The 2026-12-09 logs name e1517bf with uncommitted changes; the files they hash equal those of commit 41fd73a. |
| B41 | Limitations and real-vs-metaphor | core | yes | yes (always) | done | README Limitations section | None. |
| B42 | What would prove us wrong | core | | yes (always) | partial | FALSIFICATION.md or CLAIMS.md column | Add a claim row with a refutation condition for the paper-proof half of Theorem B (Proposition 4.1 and the converse); C1 to C18 have one. |
| B43 | Replication protocol | core | yes | yes (always) | partial | REPLICATION.md; second-machine run log | Follow REPLICATION.md on a second machine and record the result. |
| B44 | Independent replication | advanced | | yes (public scientific claims) | todo | Replication report links | A replication by another person on another machine, linked from the README. The runs in evidence/independent-replays/ were made under WSL on the same computer by other agent sessions of the same owner. |
| B45 | Peer and red-team review | recommended | | yes (always) | todo | docs/reviews/*.md | Record reviews of each release in docs/reviews/ (playbook section 9 has a 10-pass protocol); audit/ reviews the upstream preprint, not this repository. |

## Where scripts/audit-repo.sh reads differently

The audit decides most items from file names and text patterns, and reads repo.yaml only for manual items and n/a declarations, so its PASS, PART and FAIL can differ from the statuses above. Differences seen on 2026-12-09:

- It passes many items that are partial here because a file or heading exists (for example A01, A09, B01, B43). B10 and B18 pass on unrelated words: "hypothesis" in evidence/mutation-tests.log and audit/results/; "pyright" inside "Copyright" in the headers of lean/DZTeardown/ and "tsc" inside the Lean name `restrictScalars`. B44 passes on the dated rows of the replication log in REPLICATION.md, none of which is an independent replication.
- A08 fails until the CHANGELOG has a 0.1.0 heading. B17 fails because the audit does not read scripts/dev.sh or ci.yml, where the lint command is. A38 and B21 count as n/a because the flags ui and service are false, and B02 because there is no package manifest.
