<!--
SKELETON written by the scaffolding session on 2026-12-08. It holds no claims yet. Fill it from real runs only (hard rule R6).
Standard items and their exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

B04 CLAIMS.md ledger [core]
  How: Create CLAIMS.md: a table with claim id, exact claim text, where it appears, command that produces it, test that
  checks it, last verified value and date, status (verified, unverified, retracted). If a claim cannot be linked to a test,
  remove or mark it unverified.
  Done when: Every quantitative or behavioral claim in README and docs has a CLAIMS.md row with a runnable command and a
  test; no row is missing a status.

B05 Falsifiable tests per claim [core]
  How: For each claim in CLAIMS.md, write a test that would fail if the claim were false (thresholds, equalities,
  orderings). Verify the test can fail by temporarily breaking the code or the threshold once.
  Done when: Each CLAIMS.md row links to a test that passes now and was shown to fail when the claim was deliberately broken.

B42 What would prove us wrong [core]
  How: For each headline claim, write the specific observation that would refute it and how someone could look for it.
  Link these from CLAIMS.md.
  Done when: Every headline claim has a written refutation condition and a way for a third party to test it.

From the owner's research playbook (docs/paper-requirements.md has the sources):
  - Evidence level of every claim, one of: kernel-checked, certificate-checked, paper proof, numerical or conjecture
    (section 5 item 1; Gold Standard Release Checklist item 1).
  - Checklist item 38: "Title and abstract claim no more than the ledger supports."
  - Float results are labelled numerical (the Gemini playbook's wording: numerical_approximation).

Note: scripts/audit-repo.sh passes B42 when this file contains the word "Refuted", even while the column below is empty.
-->

# Claims ledger

Every claim made in README.md, docs/ and the paper, with its evidence level and the command and test that check it.

| ID | Claim (exact text) | Evidence level | Where it appears | Command | Test | Refuted if | Last verified value | Date | Status (verified / unverified / retracted) |
|---|---|---|---|---|---|---|---|---|---|

TODO(coordinator): one row per claim. Candidate claims to state and check: that the upstream proof replays under the pinned toolchain with only propext, Classical.choice and Quot.sound (command: `just test`; evidence: evidence/replay.log); that the verbatim files match the hashes in evidence/upstream.sha256; each headline theorem of lean/DZTeardown/ (command: `just axioms`); each result of the Python tests in experiments/ (command: `just experiments`, evidence level numerical unless exact).
