# Third-party notices

Material in this repository that is not original to dales-zelazko-teardown, with its licence and the evidence for that licence. Tools and libraries that are downloaded by package managers and not stored here are listed separately below.

## Stored in this repository

| Component | Source | Licence | Evidence and notes |
|---|---|---|---|
| lean/Upstream/DalesZelazkoDisproof.lean (verbatim) | Pull request lefttosolve2/open-math-agents#227766 (https://github.com/lefttosolve2/open-math-agents/pull/227766), GitHub user faddat | Apache-2.0 | The platform's submission record (upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json) contains the line "consent I publish these files under the Apache License 2.0, as when opening a pull request to lefttosolve2/open-math-agents (consent v1)" and lists the file proofs/dales-zelazko-conjecture.lean with SHA-256 9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd, the hash that evidence/upstream.sha256 records for this file. |
| lean/OMAStatements/S_dales_zelazko_conjecture.lean (verbatim) | The same pull request and platform | Apache-2.0 | upstream/pr/VERIFY.md, section Licences: "Code and Lean files: Apache License 2.0 (LICENSE)." The platform's NOTICE (see below) puts "every Lean file in proofs/, reductions/ and statements/" under the Apache License 2.0. The file's header names the source https://doi.org/10.4064/sm212-2-5 and credits GitHub user faddat. |
| upstream/pr/ (verbatim copies: Lean files, VERIFY.md, tools_check.sh, tools_oma_audit.lean, formal-conjectures pin files, pull request and submission records) | The same pull request and platform | Apache-2.0 for code and Lean files, per VERIFY.md; see the TODO for the records | upstream/pr/formal-conjectures.lakefile.toml starts with "Copyright 2025 The Formal Conjectures Authors." and an Apache License 2.0 header. |
| Contributor Covenant 2.1 (CODE_OF_CONDUCT.md) | https://www.contributor-covenant.org | CC BY 4.0 | Adapted: the project name and contact were filled in. |
| Build Standard for LLMs v1.2.0 (docs/build-standard.md, scripts/audit-repo.sh, scripts/Audit-Repo.ps1, scripts/audit-checks.tsv, repo-standard.schema.json, .github/labels.tsv, .github/ISSUE_TEMPLATE/, .cursor/rules/build-standard.mdc) | Written by the owner of this repository | CC BY 4.0 for the standard (stated in the standard's own metadata) | Copied from the owner's template; docs/build-standard.md is a byte-identical copy. |

Not stored: the audited PDF of the upstream paper. It has no stated licence, so it is not redistributed: upstream/paper/ is ignored by git, and the repository keeps only the file's SHA-256 in evidence/upstream.sha256 (df817faf1a5d0d5c7c85630084d50f70d33199c4868fbf994416f5d5816e0c7d).

## Attribution notices of the platform (Apache-2.0, section 4(d))

upstream/pr/VERIFY.md says "Details in NOTICE". The platform's NOTICE file was read on 2026-12-09 (UTC) at https://github.com/lefttosolve2/open-math-agents/blob/5b89431a214a1d60679e8d3220c670780bb78709/NOTICE, the last commit that changed it (SHA-256 of the file 0860557a923dd5f18620ae27c5c5d1e8d65f57f1c8bacccc069a4151de155dfc, the same on the default branch that day). Its attribution notice, reproduced for the verbatim files above:

> Left to Solve (https://lefttosolve.com)
> Copyright 2026 Guillaume Baud and the Left to Solve contributors.

The NOTICE also says that each Lean proof remains credited to the GitHub account named in its header. The header of lean/Upstream/DalesZelazkoDisproof.lean names no GitHub account; it credits the formalization to the AI systems "OpenAI Astra and Gemini 4 Neon", and the pull request was opened by GitHub user faddat. The platform's LICENSE file on its default branch that day was the Apache License 2.0 text (SHA-256 cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30), the licence of this repository's code ([LICENSE](LICENSE)).

## Records in upstream/pr/

The platform's NOTICE covers the files of its repository: code, the Lean files in proofs/, reductions/ and statements/, and problem texts. It does not mention pull request metadata, comments, receipts or submission records, and the submission record's consent line covers "these files", of which the record lists only the proof file. So no licence is known for upstream/pr/pr227766.json, upstream/pr/pr227766_body_comments.md, upstream/pr/receipt-65731.json and upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json.

Owner's decision (2026-12-09): the four records are kept unchanged as quoted records, with their source, the
pull request lefttosolve2/open-math-agents#227766 (https://github.com/lefttosolve2/open-math-agents/pull/227766),
where they are public; they are evidence for the audit, and their own terms are those of that source.

## Downloaded by tools, not stored here

| Component | Used for | Licence | How the licence was checked |
|---|---|---|---|
| Lean 4 toolchain (leanprover/lean4:v4.33.1, installed by elan) | Building and checking the Lean files | Apache-2.0; the binary releases bundle components under other licences | LICENSE at tag v4.33.1 of leanprover/lean4 (read on 2026-12-09 UTC) is the Apache License 2.0. LICENSES at the same tag lists what the binary releases bundle: the LLVM Project (Apache-2.0 with LLVM exceptions, older parts under the University of Illinois/NCSA licence), the GNU C Library (LGPL 2.1, parts under other licences), the GNU MP library (LGPL 3), CaDiCaL (MIT) and leantar (Apache-2.0). |
| Mathlib and its Lake dependencies (batteries, aesop, Qq, plausible, proofwidgets, importGraph, LeanSearchClient), fetched into lean/.lake/packages/ | Mathematics library for the Lean files | Apache-2.0 | The seven dependencies carry byte-identical copies of the Apache License 2.0 text; Mathlib's copy differs only in the bracket style of the appendix. |
| numpy 2.0.2 (requirements.txt) | Python numerical checks in experiments/ | BSD | The installed package's metadata carries the BSD licence text and the classifier "License :: OSI Approved :: BSD License". |
| PyMuPDF 1.26.5 (imported by scripts/render_pdf_pages.py, not in requirements.txt) | Rendering PDF pages to images for the auditors | GNU AGPL 3.0 or Artifex commercial licence | The installed package's metadata reads "Dual Licensed - GNU AFFERO GPL 3.0 or Artifex Commercial License". |
| tectonic (0.17.0 on the build machine on 2026-12-09; paper/build/tectonic-run.txt does not record the version used) | Building the paper | MIT | LICENSE at tag tectonic@0.17.0 of tectonic-typesetting/tectonic (read on 2026-12-09 UTC) opens with "Tectonic is licensed under the MIT License" and notes that the system it derives from uses many other open-source licences. The TeX files and fonts that tectonic downloads at build time have their own licences, which were not checked; paper/build/main.pdf embeds Computer Modern fonts (CMR10, CMMI10 and others). paper/build/ is ignored by git. |
| elan, gitleaks, osv-scanner, just (downloaded by the CI and release workflows) | Installing Lean; secret and dependency scans; the release task runner | elan Apache-2.0, gitleaks MIT, osv-scanner Apache-2.0, just CC0-1.0 | GitHub's licence detection for each project's repository (default branch, 2026-12-09 UTC). Not checked at the pinned versions. |
