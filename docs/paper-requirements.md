# Paper requirements

What the paper, the claims ledger (CLAIMS.md) and every release must contain to be defensible, from four of the owner's documents. Quotes are exact and name their file and section.

- [D] DEFENSIBLE_INDEPENDENT_AI_RESEARCH_PLAYBOOK.md, edition 1.3
- [G] GEMINI_INDEPENDENT_SCIENTIST_VERIFICATION_PLAYBOOK.txt, merged edition 1.3. Its "Read first" note: "Where it conflicts with the added sections or with the Defensible Independent AI Research Playbook v1.3, follow those."
- [T] "This too.....different angle but importa.txt", notes on provenance and attribution
- [L] Listen.txt, notes on publishing vocabulary

The owner's explicit instructions override all four (AGENTS.md, rule R8).

## 1. Standing rules of the owner

- No signing. [D] Audit findings, row 5: "Resolved by your rule: no signing of commits or tags. Provenance comes from the release commit SHA, the Zenodo DOI, the SWHID and artifact attestations, none of which block a push."
- Nothing blocks a commit or push. [D] Revision history, 1.2 (4): "Your standing rules applied: no signing of commits or tags, CI only reports and never blocks, no SBOM step, and the checklist gates a DOI or paper release, never a commit or push."
- The owner writes every message to outside communities. [D] Audit findings, row 11: "Write every Zulip post and PR description yourself. Upstream only lemmas you can explain unaided. Disclose the tools used." Row 19: "Write every reply to editors yourself." [G] Revisions, Step 5 conflict: "Write the five sentences yourself; use AI only to check facts and links."
- No entity. [D] Audit findings, row 1: "Change everything to 'Alexander S. Donahue (independent researcher)' until the LLC is formed." No company exists today.
- Honest history. [D] Audit findings, row 2: "Describe only the CRediT roles and human research acts you actually performed; never rewrite the history to fit a venue's eligibility rule."

## 2. Evidence levels: tag every claim

- [D] section 8, item 1: "Claims ledger lists every claim with its tag: kernel-checked, certificate-checked, paper proof, numerical or conjecture." The paper carries the same tagged list ([D] section 5, item 1).
- Floating point: [G] Adversarial Red-Team, Floating-point illusion: "label any float64 numerical solver explicitly as numerical_approximation". Results of experiments/ are numerical unless computed exactly (fractions.Fraction).
- Kernel-checked: [D] section 8, item 3: "`#print axioms` for each headline theorem is within propext, Classical.choice and Quot.sound." [D] section 1: "Paste the real output, never a paraphrase".
- The statement says what is claimed: [D] section 8, item 8: "Non-vacuity witness lemma for every hypothesis bundle of every headline theorem." Item 10: "Statement-fidelity table complete, with each row signed off by you." Item 12 adds an adversarial test of the definitions.
- Vocabulary. [L]: "Logically, disproving a statement \(P\) is the exact same thing as proving its negation". A fatal flaw in a published proof calls for a retraction, not an erratum or corrigendum ([L], the note on fatal flaws).

## 3. Never claim

- [D] section 5, item 6: "no 'breakthrough' or 'solves' unless the statement is fully kernel-checked and fidelity-audited."
- [D] section 8, item 38: "Title and abstract claim no more than the ledger supports."
- Novelty: [G] Adversarial Red-Team, Unchecked literature rediscovery: "frame results as "to our knowledge, not previously formalized" until specialists verify". Keep a dated literature search log ([D] section 8, item 15).
- Peer review that did not happen: [D] Palomar checklist, step 5: "Remember: registration says the mechanical checks passed, not that peers reviewed it."
- AI authorship or a non-existent affiliation: [D] section 4, template: "The author takes full responsibility for all content. No AI is listed as an author." [D] section 3: "keep the affiliation empty until an entity exists."
- [D] section 6: ai.viXra.org "must never be your primary venue or your citation of record".

## 4. AI-use disclosure

- [D] section 4, policy table, Zenodo row: "AI as a tool only; must rest on human-conducted research; disclose; no AI creators (Apr 27, 2026)". Match each venue's own wording ([D] section 8, item 40).
- Use the AI-CONTRIBUTION STATEMENT template of [D] section 4: author with ORCID, human contributions as CRediT roles, AI tools with model, version, provider and dates, what AI did not do, and where the logs are archived. [D] section 8, item 32: "AI-contribution statement plus CRediT roles; no AI authors."
- [D] section 4: "Archive the prompt and transcript logs with a hash. You don't have to publish them, but you must be able to produce them." Redact secrets, tokens, private emails and other people's personal data first ([D] section 8, item 33).
- The submission record of the audited proof (upstream/pr/submission-04f1cdb91aa7dff0e284cf96.json) names the agent "antigravity" and the model "OpenAI Astra + Gemini 4 Neon + Hydrogen". Report this as recorded.
- Every reference must resolve (doi.org, arXiv ID, ISBN), and a retraction check is run ([D] section 4; section 8, item 16).

## 5. Provenance stack

- ORCID 0009-0006-8168-9648. [D] section 3: "ORCID: add works by DOI so they are not only self-asserted, and keep the affiliation empty until an entity exists." Zenodo does not write to ORCID; DataCite's ORCID Auto-Update must be on ([G] Revisions, ORCID template issue).
- DOI and SWHID. [D] section 3: "Zenodo GitHub integration issues one concept DOI plus a DOI per version. Software Heritage adds an SWHID per release." Cite the version DOI for a specific claim ([D] section 5, item 7).
- Metadata. [D] section 8, item 30: "CITATION.cff validates and carries the DOI and SWHID." With .zenodo.json and codemeta.json these form what [T] calls "The Metadata Trifecta" (Layer 3, item 1). All three exist here, with TODO markers for the DOI, SWHID and AI disclosure.
- Licences. [D] section 5, item 5: "CC-BY-4.0 for text, Apache-2.0 for code (matches Mathlib), CC0 or CC-BY for data." [T]: "make sure your license files explicitly say CC BY 4.0 rather than "CCNY 4.0,"". Credit all third-party material ([D] section 8, item 24).
- Hashes and tags. [D] section 8, item 25: "MANIFEST.sha256 of all artifacts." Item 27: "Release tag created (plain tag; no signing under your rule)." Item 28: artifact attestation (needs a public repository; the release workflow continues without it).
- Order. [D] section 8, item 43: "Release order followed: Zenodo DOI and Software Heritage → GitHub → blueprint → Palomar → Zulip → OSF Preprints/journal → ai.viXra.org last, and only once every item above is done." Publishing this repository needs the owner's explicit approval first (AGENTS.md).

## 6. Before every paper or DOI release

Run the 43-item Gold Standard Release Checklist ([D] section 8) and the 10-pass review ([D] section 9). [D] section 8: "Run before every paper or DOI release. A 'no' means don't cut that release yet. It never blocks a commit or a push, and CI only reports." Corrections go to ERRATA.md and the CHANGELOG under a version that matches the tag and the DOI version ([D] section 8, item 39).

## 7. Conflicts in the sources, resolved by the owner's rules

- Signing: [G] Execute in Order, step 3, "push a GPG-signed v1.0.0 tag"; [T] Master End-to-End Release Workflow, step 3, "Sign & Freeze: GPG/Sigstore-sign your Git release tag". Overridden: no signing.
- Blocking CI: [G] CI Axiom Gate template, "Fails the GitHub Actions build automatically". Overridden: CI only reports.
- Affiliation: [T] Layer 3, item 1 has .zenodo.json fill in "funding/affiliation (Independent Researcher)"; [D] section 3 keeps it empty. No affiliation is given here.
- Automation: [T] closing lines ("it's already automatic.  end to end.", "Prompt to publishing and shipping and deploying") conflict with the human-written outreach rule, the human-research basis Zenodo requires, and the owner's approval before publication. Nothing here publishes automatically.
