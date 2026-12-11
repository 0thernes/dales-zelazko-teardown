# AGENTS.md

Canonical instructions for every coding agent working in this repository (Codex, OpenCode, Claude Code, Gemini CLI, Antigravity, Cursor, Grok Build, Grok Bot and others).
CLAUDE.md, GEMINI.md, .cursor/rules/build-standard.mdc and llms.txt only point here. Edit this file, never the pointers.
Full standard: docs/build-standard.md (Build Standard for LLMs v1.2.0, 90 items). Read the relevant items before building.
After every change to this file, run `just llms` so that llms-full.txt is regenerated from it.

## Project

- Name: dales-zelazko-teardown
- Purpose: Independent audit and kernel replay of a claimed counterexample to the Dales–Żelazko conjecture, with a formalized finiteness dichotomy that says when the conjecture does hold.
- Owner: Alexander Stephen Donahue (GitHub 0thernes, ORCID 0009-0006-8168-9648), Independent Researcher. There is no company: never write a company name as author, affiliation or copyright holder, and write no email address anywhere.
- Visibility: public at https://github.com/0thernes/dales-zelazko-teardown since 2026-12-09, with the owner's approval. Code: MIT OR Apache-2.0; text, paper, docs, audit notes and logs: CC BY 4.0. Do not change visibility, settings or releases, and do not run `gh` for anything but reading, unless the owner approves it explicitly.
- Manifest: repo.yaml (project type, stack, flags and per-item status; schema in repo-standard.schema.json). Per-item reasons and open work: docs/standard-applicability.md.
- Stack: Lean 4 `leanprover/lean4:v4.33.1` (pinned in lean/lean-toolchain) with Mathlib at commit `0df444a360eaa60ab8c11dca51a86af692955474` (pinned in lean/lakefile.toml and lean/lake-manifest.json); Lake libraries `OMAStatements`, `Upstream` and `DZTeardown`; Python 3 for small experiments (numpy pinned in requirements.txt); LaTeX via tectonic for the paper; bash scripts. Development platform so far: Windows 11 with Git Bash.
- Layout:
  - lean/: the Lake workspace. lean/Upstream/ and lean/OMAStatements/ hold verbatim upstream files; lean/DZTeardown/ holds our own theorems; lean/Audit/ holds the replay guards and axiom reports (no mathematics).
  - upstream/pr/: verbatim copies of the files and records of pull request lefttosolve2/open-math-agents#227766. upstream/paper/ is ignored by git: the audited PDF has no stated licence and must not be redistributed; only its SHA-256 is kept.
  - audit/: auditors' notes and results. evidence/: hashes and logs from real runs. experiments/: Python numerical checks of Section 5 of the paper. paper/: LaTeX sources of the paper (paper/build/ is build output and ignored).
  - scripts/: replay.sh (kernel replay), check_axioms.sh (axiom and forbidden-token check), check_statements.sh (the statements of our theorems against tests/golden/statements.txt), negative-tests.sh (bad inputs the checker must reject), mutation-tests.sh (breaks each safeguard in a temporary copy; a test must fail), dev.sh (backend of the task runner), audit-repo.sh and Audit-Repo.ps1 (standard audit), render_pdf_pages.py (renders PDF pages to PNG for auditors), memory-sampler.ps1 (Windows: samples the memory of the Lean processes during a run).
  - tests/: fixtures for scripts/negative-tests.sh (tests/check_axioms/), the golden statements (tests/golden/statements.txt), and tests of the scripts (tests/test_*.sh: the replay's order and stops, dev.sh's Lake calls, its choice of Python and its argument checks, the statement check, and the determinism of the Python checks).
  - docs/: build-standard.md (copy of the standard), adr/ (decision records), standard-applicability.md, paper-requirements.md, architecture.md, configuration.md, run-log.md, faq.md, glossary.md, threat-model.md.
- Status: experimental (change to active, maintenance-only or archived when true)
- Owner's standing rules for this project (quoted with sources in docs/paper-requirements.md): no signing of commits or tags; CI and checklists only report and never block a commit or push; messages to outside communities (Lean Zulip, GitHub comments, editors, reviewers) are written by the owner, never drafted for posting by an agent; AI is a tool, never an author.

## Commands

Use the task runner (A31). The justfile delegates to scripts/dev.sh; `bash scripts/dev.sh <command>` is the same thing without just. Run Lean steps strictly one at a time.

- just setup: elan installs the toolchain pinned in lean/lean-toolchain; inside lean/, `lake exe cache get` fetches the Mathlib build cache; Python packages from requirements.txt
- just build: `lake build` inside lean/, one target at a time in dependency order (OMAStatements, Upstream, then the DZTeardown modules)
- just test: scripts/replay.sh, scripts/check_axioms.sh, scripts/negative-tests.sh, the script tests tests/test_*.sh, scripts/mutation-tests.sh, then the Python tests in experiments/
- just axioms: build every Lean target one at a time and check the axioms of our own theorems (lean/Audit/Axioms.lean and lean/Audit/AxiomsExtras.lean); writes evidence/axioms.log (or AXIOMS_LOG), then runs scripts/check_axioms.sh and scripts/check_statements.sh on it
- just experiments: the Python tests in experiments/ only; writes evidence/experiments.log
- just script-tests: tests of the scripts with fake lean, lake and python programs (no Lean process starts); writes evidence/script-tests.log
- just mutation-tests: breaks each safeguard and each Python-tested claim in a temporary copy and checks that a test fails; writes evidence/mutation-tests.log
- just lint: linters, report-only
- just bench: prints that no benchmarks apply (the project states no speed or efficiency claim)
- just paper: builds paper/main.tex with tectonic into paper/build/; writes evidence/paper-build.log
- just reproduce: clean replay end to end into evidence/ (removes lean/.lake/build first; keeps the Mathlib cache)
- just audit: score this repo against the standard (scripts/audit-repo.sh)
- just llms: regenerate llms-full.txt from AGENTS.md and docs/build-standard.md
- just release X.Y.Z: bump VERSION, CITATION.cff and codemeta.json, commit, make a plain annotated tag vX.Y.Z, and push only if a remote named origin exists (the release workflow then publishes notes, SHA256SUMS and, on public repos, attestations)

## Hard rules

- R1. Nothing may gate, block or slow a commit or push. No branch protection, no required status checks, no commit or tag signing requirements, no git hooks (pre-commit, pre-push, commit-msg), no push protection, no merge queues, and no coverage, lint, SAST (such as CodeQL) or SBOM requirement that fails or blocks anything; those tools may only report.
- R2. Commit and push straight to main. No pull requests and no feature branches. Fixes for failing checks are follow-up commits to main.
- R3. CI is informational. CI reports results on every push. A red CI run is a finding to fix, never a barrier.
- R4. Banned tools and files. No Dependabot or Renovate auto-PRs, no PR templates, no CodeRabbit, no Copilot review or .github/copilot-instructions.md, no FUNDING file unless the owner asks.
- R5. One-person lean, not corporate. Prefer one file over a framework, one command over a checklist, plain text over portals. Add process only if it directly helps the owner build or prove the work.
- R6. Never fabricate. Every claim, number, badge, screenshot and test result must come from a real run of the current code. Unverified means labeled unverified.
- R7. Classify every finding. Each finding is exactly one of: bug, error, issue, problem, concern, dilemma, conflict, gap, hole, blindspot (definitions below).
- R8. Precedence when rules collide. Owner's explicit instruction, then these hard rules, then this standard's items, then ecosystem conventions.

## Finding classes

Classify every finding as exactly one:

- bug: A defect in program logic: the code runs but does something different from its specification or intent.
- error: A wrong artifact or failed execution outside program logic: an incorrect number, claim, doc, config, version, build or command.
- issue: A weakness in something that exists: it works and is not wrong, but it is unclear, inconsistent, fragile or hard to maintain.
- problem: An external obstacle that blocks progress and is not caused by the project's own code or artifacts.
- concern: A risk that has not caused harm yet: something that could fail, mislead, cost money or create security or legal exposure later.
- dilemma: A trade-off between two or more valid options where the right choice depends on the owner's priorities.
- conflict: Two requirements, sources or rules contradict each other, so satisfying one violates the other.
- gap: Something required or expected is missing: a file, feature, doc or item this standard or the task calls for does not exist yet, but nothing present is wrong.
- hole: A missing check or safeguard: a path that nothing verifies or protects, so a defect could get through unnoticed.
- blindspot: Something outside current attention: a user, platform, failure mode or assumption nobody has examined, so what is wrong there is unknown.

## Order of operations

1. Read the project's AGENTS.md first (create it if missing, using item A32), then this standard.
2. Decide which items apply: evaluate applies_when for all 90 items and list not-applicable ones with a reason.
3. Do the minimum core set (below) before anything else.
4. Then do remaining core items, then recommended, then advanced, ordered by effort (S before M before L).
5. For each item, run its 'done when' check and save its evidence artifact in the repo.
6. Commit small, meaningful commits straight to main and push after each working step. Never open a PR or feature branch.
7. Report results: items done, items not applicable (with reason), items not done, and every finding classified as exactly one of the ten finding classes.

Since 2026-12-09 the repository is public (see Project): step 6 means commits to main, pushed to origin.

## Minimum core set

- A01 README with a one-line purpose
- A03 Quickstart that works from a clean clone
- A06 LICENSE
- A07 CHANGELOG
- A08 Semantic version, tags and a single version source
- A09 Automated tests that pass
- A10 Informational CI
- A12 .gitignore
- A24 No secrets, build output or huge files committed
- A31 Task runner with one-word commands
- A32 Agent entry points: AGENTS.md canonical, plus CLAUDE.md, GEMINI.md, Cursor rules, llms.txt
- B01 Reproducible build from a clean clone
- B02 Pinned toolchains and lockfiles
- B04 CLAIMS.md ledger
- B05 Falsifiable tests per claim
- B06 Negative tests
- B07 Regression test per fixed bug
- B41 Limitations and real-vs-metaphor
- B43 Replication protocol

## Checklist (tier in brackets; details and 'done when' checks in docs/build-standard.md)

Current status and the reason for every not-applicable item: repo.yaml and docs/standard-applicability.md.

Part A: Repo Fundamentals

- [ ] A01 README with a one-line purpose [core]
- [ ] A02 Badge ribbon [recommended]
- [ ] A03 Quickstart that works from a clean clone [core]
- [ ] A04 Usage examples [core]
- [ ] A05 Demo media [recommended]
- [ ] A06 LICENSE [core]
- [ ] A07 CHANGELOG [core]
- [ ] A08 Semantic version, tags and a single version source [core]
- [ ] A09 Automated tests that pass [core]
- [ ] A10 Informational CI [core]
- [ ] A11 Releases [recommended]
- [ ] A12 .gitignore [core]
- [ ] A13 .gitattributes and .editorconfig [recommended]
- [ ] A14 CONTRIBUTING guide [recommended]
- [ ] A15 CODE_OF_CONDUCT [recommended]
- [ ] A16 SECURITY.md [core]
- [ ] A17 SUPPORT.md [recommended]
- [ ] A18 Issue templates [recommended]
- [ ] A19 About description and topics [core]
- [ ] A20 docs/ folder [recommended]
- [ ] A21 Architecture Decision Records [recommended]
- [ ] A22 CITATION.cff [advanced]
- [ ] A23 Clean history and correct identity [core]
- [ ] A24 No secrets, build output or huge files committed [core]
- [ ] A25 Cross-platform CI [recommended]
- [ ] A26 Social preview image [recommended]
- [ ] A27 Pages demo or docs site [advanced]
- [ ] A28 Package manifest [recommended]
- [ ] A29 ROADMAP.md [recommended]
- [ ] A30 Labels for the finding classes [recommended]
- [ ] A31 Task runner with one-word commands [core]
- [ ] A32 Agent entry points: AGENTS.md canonical, plus CLAUDE.md, GEMINI.md, Cursor rules, llms.txt [core]
- [ ] A33 Environment and configuration documented [core]
- [ ] A34 Observability basics: logs, errors, health [recommended]
- [ ] A35 Data, migrations, backups and an offsite repo mirror [recommended]
- [ ] A36 One-command deploy and rollback [recommended]
- [ ] A37 Performance budgets [advanced]
- [ ] A38 Accessibility and internationalization [core]
- [ ] A39 Third-party licensing and attribution [recommended]
- [ ] A40 AI components pinned, evaluated and budgeted [core]
- [ ] A41 Deprecation and upgrade path [advanced]
- [ ] A42 Maintenance status [recommended]
- [ ] A43 examples/ directory [recommended]
- [ ] A44 FAQ and glossary [recommended]
- [ ] A45 Privacy and personal-data handling [core]

Part B: Verification Ladder: prove it isn't BS

- [ ] B01 Reproducible build from a clean clone [core]
- [ ] B02 Pinned toolchains and lockfiles [core]
- [ ] B03 Determinism checks [core]
- [ ] B04 CLAIMS.md ledger [core]
- [ ] B05 Falsifiable tests per claim [core]
- [ ] B06 Negative tests [core]
- [ ] B07 Regression test per fixed bug [core]
- [ ] B08 Golden and snapshot tests [recommended]
- [ ] B09 Contract and API tests [recommended]
- [ ] B10 Property-based tests [core]
- [ ] B11 Differential testing [recommended]
- [ ] B12 Reference implementation as test oracle [recommended]
- [ ] B13 Mutation testing [recommended]
- [ ] B14 Metamorphic testing [advanced]
- [ ] B15 Fuzzing [recommended]
- [ ] B16 Sanitizers and runtime checkers [core]
- [ ] B17 Static analysis and linters, report-only [recommended]
- [ ] B18 Strict type checking [recommended]
- [ ] B19 Concurrency and race testing [advanced]
- [ ] B20 Numeric and floating-point stability [advanced]
- [ ] B21 Failure injection [advanced]
- [ ] B22 Formal specification and proof [advanced]
- [ ] B23 Design model checking [advanced]
- [ ] B24 Verified implementation language [advanced]
- [ ] B25 Bounded model checking of real code [advanced]
- [ ] B26 Honest benchmarks [core]
- [ ] B27 Performance tracking over time, report-only [advanced]
- [ ] B28 Controls and multiple seeds [core]
- [ ] B29 Significance testing [core]
- [ ] B30 Effect sizes and confidence intervals [core]
- [ ] B31 Multiple-comparison correction [recommended]
- [ ] B32 Pre-registration of hypotheses [advanced]
- [ ] B33 ML evaluation on held-out data [core]
- [ ] B34 AI hallucination and regression evals [core]
- [ ] B35 Security scanning, report-only, with optional SBOM [recommended]
- [ ] B36 Threat model [recommended]
- [ ] B37 Release hashes and checksums [core]
- [ ] B38 Build provenance and attestations [recommended]
- [ ] B39 Data checksums and dataset versioning [recommended]
- [ ] B40 Audit trail [recommended]
- [ ] B41 Limitations and real-vs-metaphor [core]
- [ ] B42 What would prove us wrong [core]
- [ ] B43 Replication protocol [core]
- [ ] B44 Independent replication [advanced]
- [ ] B45 Peer and red-team review [recommended]

## Known traps

- Run one Lean process that imports Mathlib at a time, sub-agents included. On Windows each one committed up to 9.0 GB (most 7.6 to 9.0 GB; Dichotomy.lean and Corollaries.lean about 3.1 and 3.7 GB) of memory on 2026-12-09 (evidence/memory-samples.log, evidence/interrupted-run-2026-12-09/); on 2026-12-08 several at once hit the Windows commit limit, and builds failed with "failed to read file ... .olean" and exit code 0xC000012D (evidence/shared-workspace-runs/replay-attempt2-out-of-memory.log).
- One `lake build` call with several targets, or a plain `lake build`, lets Lake compile independent modules in parallel: two Lean processes. The scripts ask Lake for one target at a time (LEAN_TARGETS in scripts/dev.sh; step 2 of scripts/replay.sh), and tests/test_replay.sh and tests/test_dev_lake_order.sh check that.
- Never edit, reformat or re-encode lean/Upstream/, lean/OMAStatements/ or upstream/. scripts/replay.sh compares the two Lean files with their SHA-256 in evidence/upstream.sha256 and stops before building if either differs; .gitattributes marks these paths `-text`.
- Never run the upstream shell scripts (upstream/pr/tools_check.sh).
- lean/OMAStatements/S_dales_zelazko_conjecture.lean states the open problem with `sorry` on purpose, so its build prints `declaration uses sorry`. That warning is expected; the replay checks the negation of the statement's type, and scripts/check_axioms.sh rejects `sorryAx` in any axiom report.
- `just reproduce` (scripts/dev.sh reproduce) deletes lean/.lake/build, the compiled output of this workspace, before it rebuilds; the Mathlib cache in lean/.lake/packages stays. Do not start it while another session uses those build files.
- Paths contain spaces: quote them, or use `-LiteralPath` in PowerShell.
- Never create a drive-letter mapping (`subst`, `net use`, `New-PSDrive -Persist`) to get around a path with spaces; quote the path instead. The owner does not want drive-letter mappings on this machine.
- Run `lean --version` and `lake --version` inside lean/: elan takes the toolchain from lean/lean-toolchain, and there is no lean-toolchain at the repository root.
- evidence/upstream.sha256 also lists the upstream/paper/ files, which are not in git. Check single entries (as scripts/replay.sh does); `sha256sum -c` over the whole file reports those files as missing.
- Logs can capture absolute local paths that contain the local user name: two logs in evidence/shared-workspace-runs/ had to be redacted (audit/REPLAY.md). Check a new log before committing it.
- Write open placeholders as `TODO(fill): ...`. scripts/audit-repo.sh counts only that spelling, so a placeholder written any other way is not counted.
- If a statement in lean/Audit/Axioms.lean or AxiomsExtras.lean changes on purpose, `just axioms` fails at scripts/check_statements.sh. Review the new statements with `bash scripts/check_statements.sh --print`, write them to tests/golden/statements.txt, and say why in the commit.
- The Python checks of claims C8 to C10 assert inequalities that hold for every subspace, so they cannot refute those claims; do not call them falsification tests. Their value is in catching wrong constants and wrong model code (scripts/mutation-tests.sh).
- A change to scripts/, tests/, experiments/ or lean/ makes the SHA-256 lines in the evidence logs stale. Rerun `just reproduce` (or the matching `just` command) before relying on those logs, and commit new logs together with the files they describe or right after them.
- lean/Audit/Axioms.lean and AxiomsExtras.lean set `pp.funBinderTypes` and `pp.piBinderTypes`, so the golden file shows binder types. scripts/check_axioms.sh allows `set_option` only in the form `set_option pp.NAME VALUE`; any other `set_option` fails the token scan.
- `scripts/dev.sh build`, `axioms` and scripts/replay.sh refuse to start without the prebuilt Mathlib (lean/.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean): run `bash scripts/dev.sh setup lean` first. Tests point MATHLIB_OLEAN at a stand-in file.
- `just axioms` ends with `leanchecker` on each of our four modules, one process at a time (about 20 s each on Windows). A new module of declarations belongs in OUR_MODULES in scripts/dev.sh and in tests/test_dev_lake_order.sh.
- Several sessions may work in this checkout. Before committing, run `git status` and `git log -3`, and never overwrite another session's evidence logs without saying so in docs/run-log.md.
