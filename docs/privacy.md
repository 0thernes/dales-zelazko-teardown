# Personal data in this repository

What personal data the repository holds, where it comes from, why it is kept and how to ask for its
removal (Build Standard A45).

| Data | Where | Source | Why it is kept |
|---|---|---|---|
| GitHub logins of the pull request's author and commenters, the author's display name, and the author's own public contact links quoted in one comment | `upstream/pr/` | the public pull request lefttosolve2/open-math-agents#227766, copied verbatim on 2026-12-08 | provenance of the audited submission; the files are hash-pinned in `evidence/upstream.sha256`, so they are kept unchanged (owner's decision of 2026-12-09) |
| The owner's name, affiliation ("Independent Researcher") and ORCID | README.md, CITATION.cff, codemeta.json, .zenodo.json, the paper, LICENSE-MIT, LICENSE-docs | the owner | authorship and citation |
| The owner's git email address | commit metadata | the owner's git configuration | kept by the owner's choice of 2026-12-09; it appears in no file |
| Absolute paths of the owner's workspace and of session scratchpads (no user name) | audit/results/*.json, audit/BRIEF.md, copied replay logs | the AI sessions' records | provenance pointers (docs/threat-model.md, asset 7) |

The repository collects nothing from its users: no script sends data anywhere, and CI uploads only
the logs it writes to the workflow run.

To ask for removal of data about you, open an issue or contact the owner as described in
[SUPPORT.md](../SUPPORT.md). Text quoted from the pull request can be redacted in a later version; the
redaction then changes the recorded hashes, and the change is noted in CHANGELOG.md.
