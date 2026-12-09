# Third-party notices

Material in this repository that is not original to dales-zelazko-teardown, with its licence and the evidence for that licence. Tools and libraries that are downloaded by package managers and not stored here are listed separately below.

## Stored in this repository

| Component | Source | Licence | Evidence and notes |
|---|---|---|---|
| lean/Upstream/DalesZelazkoDisproof.lean (verbatim) | Pull request lefttosolve2/open-math-agents#227766 (https://github.com/lefttosolve2/open-math-agents/pull/227766), GitHub user faddat | Apache-2.0 | The platform's submission record (upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json) contains the line "consent I publish these files under the Apache License 2.0, as when opening a pull request to lefttosolve2/open-math-agents (consent v1)" and lists the file proofs/dales-zelazko-conjecture.lean with SHA-256 9a4834d84035cb00e18e35f12781f89c625d6307db653dfd985d4901d33c99dd, the hash that evidence/upstream.sha256 records for this file. |
| lean/OMAStatements/S_dales_zelazko_conjecture.lean (verbatim) | The same pull request and platform | Apache-2.0 | upstream/pr/VERIFY.md, section Licences: "Code and Lean files: Apache License 2.0 (LICENSE)." The file's header names the source https://doi.org/10.4064/sm212-2-5 and credits GitHub user faddat. |
| upstream/pr/ (verbatim copies: Lean files, VERIFY.md, tools_check.sh, tools_oma_audit.lean, formal-conjectures pin files, pull request and submission records) | The same pull request and platform | Apache-2.0 for code and Lean files, per VERIFY.md; see the TODO for the records | upstream/pr/formal-conjectures.lakefile.toml starts with "Copyright 2025 The Formal Conjectures Authors." and an Apache License 2.0 header. |
| Contributor Covenant 2.1 (CODE_OF_CONDUCT.md) | https://www.contributor-covenant.org | CC BY 4.0 | Adapted: the project name and contact were filled in. |
| Build Standard for LLMs v1.2.0 (docs/build-standard.md, scripts/audit-repo.sh, scripts/Audit-Repo.ps1, scripts/audit-checks.tsv, repo-standard.schema.json, .github/labels.tsv, .github/ISSUE_TEMPLATE/, .cursor/rules/build-standard.mdc) | Written by the owner of this repository | CC BY 4.0 for the standard (stated in the standard's own metadata) | Copied from the owner's template; docs/build-standard.md is a byte-identical copy. |

Not stored: the audited PDF of the upstream paper. It has no stated licence, so it is not redistributed: upstream/paper/ is ignored by git, and the repository keeps only the file's SHA-256 in evidence/upstream.sha256 (df817faf1a5d0d5c7c85630084d50f70d33199c4868fbf994416f5d5816e0c7d).

TODO(coordinator): VERIFY.md says "Details in NOTICE", and Apache-2.0 section 4(d) requires redistributed works to carry the attribution notices of the original's NOTICE file. Obtain the platform's LICENSE and NOTICE files, add any required notices here, then remove this line.

TODO(coordinator): the submission record's consent line covers "these files", and the record lists only proofs/dales-zelazko-conjecture.lean. Confirm the licence of the statement file and of the records in upstream/pr/ (pull request JSON, comments, receipt, submission record), then remove this line.

## Downloaded by tools, not stored here

| Component | Used for | Licence | How the licence was checked |
|---|---|---|---|
| Lean 4 toolchain (leanprover/lean4:v4.33.1, installed by elan) | Building and checking the Lean files | Apache-2.0 | TODO(coordinator): not checked from a file in this repository; verify. |
| Mathlib and its Lake dependencies (batteries, aesop, Qq, plausible, proofwidgets, importGraph, LeanSearchClient), fetched into lean/.lake/packages/ | Mathematics library for the Lean files | Apache-2.0 | The seven dependencies carry byte-identical copies of the Apache License 2.0 text; Mathlib's copy differs only in the bracket style of the appendix. |
| numpy 2.0.2 (requirements.txt) | Python falsification tests in experiments/ | BSD | The installed package's metadata carries the BSD licence text and the classifier "License :: OSI Approved :: BSD License". |
| PyMuPDF 1.26.5 (imported by scripts/render_pdf_pages.py, not in requirements.txt) | Rendering PDF pages to images for the auditors | GNU AGPL 3.0 or Artifex commercial licence | The installed package's metadata reads "Dual Licensed - GNU AFFERO GPL 3.0 or Artifex Commercial License". |
| tectonic | Building the paper | TODO(coordinator): not checked; verify | |
