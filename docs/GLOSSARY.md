<!--
SKELETON written by the scaffolding session on 2026-12-08. Define terms only as they are used in this repository (hard rule R6).
Standard item and its exact requirements (Build Standard for LLMs v1.2.0, docs/build-standard.md):

A44 FAQ and glossary [recommended]
  How: Keep docs/glossary.md with each project-specific term, a one-sentence definition and where it appears in code,
  including the ten finding classes and any metaphors versus literal terms.
  Done when: docs/faq.md exists with at least 5 real questions answered with links to evidence or docs, and every
  project-specific term used in the README is defined in docs/glossary.md.

File name: the brief for this repository asked for docs/GLOSSARY.md; the standard and scripts/audit-repo.sh use
docs/glossary.md. On case-sensitive file systems (Linux CI) the audit does not find this file.
-->

# Glossary

## Project terms

| Term | Definition | Where in code |
|---|---|---|
| Dales–Żelazko conjecture | TODO(coordinator) | lean/OMAStatements/S_dales_zelazko_conjecture.lean |
| Counterexample, disproof | TODO(coordinator): a disproof of a statement P is a proof of its negation, not-P | lean/Upstream/DalesZelazkoDisproof.lean |
| Witness (to a negation) | TODO(coordinator): to refute "for all x, P(x)", an x0 with a proof that P(x0) fails | lean/Audit/Replay.lean (third guard) |
| Finiteness dichotomy | TODO(coordinator) | lean/DZTeardown/Dichotomy.lean |
| Kernel replay | TODO(coordinator) | scripts/replay.sh |
| leanchecker | TODO(coordinator) | scripts/replay.sh, step 4 |
| `#print axioms`, axiom allowlist | TODO(coordinator): the allowlist is propext, Classical.choice and Quot.sound | lean/Audit/Replay.lean, lean/Audit/Axioms.lean, scripts/check_axioms.sh |
| `sorry`, `sorryAx` | TODO(coordinator) | lean/OMAStatements/S_dales_zelazko_conjecture.lean, scripts/check_axioms.sh |
| Verbatim upstream files | TODO(coordinator) | lean/Upstream/, lean/OMAStatements/, upstream/pr/, evidence/upstream.sha256 |
| Statement fidelity | TODO(coordinator) | TODO(coordinator) |
| Evidence level | TODO(coordinator): kernel-checked, certificate-checked, paper proof, numerical or conjecture | CLAIMS.md |
| Erratum, corrigendum, retraction | TODO(coordinator) | CHANGELOG.md, LIMITATIONS.md |

TODO(coordinator): add every other project-specific term used in README.md, and list metaphors (for example "teardown") with their literal meaning.

## Finding classes

Every finding is classified as exactly one of these (definitions from AGENTS.md and the Build Standard).

| Term | Definition | Where in code |
|---|---|---|
| bug | A defect in program logic: the code runs but does something different from its specification or intent. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| error | A wrong artifact or failed execution outside program logic: an incorrect number, claim, doc, config, version, build or command. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| issue | A weakness in something that exists: it works and is not wrong, but it is unclear, inconsistent, fragile or hard to maintain. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| problem | An external obstacle that blocks progress and is not caused by the project's own code or artifacts. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| concern | A risk that has not caused harm yet: something that could fail, mislead, cost money or create security or legal exposure later. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| dilemma | A trade-off between two or more valid options where the right choice depends on the owner's priorities. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| conflict | Two requirements, sources or rules contradict each other, so satisfying one violates the other. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| gap | Something required or expected is missing: a file, feature, doc or item this standard or the task calls for does not exist yet, but nothing present is wrong. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| hole | A missing check or safeguard: a path that nothing verifies or protects, so a defect could get through unnoticed. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
| blindspot | Something outside current attention: a user, platform, failure mode or assumption nobody has examined, so what is wrong there is unknown. | .github/labels.tsv, .github/ISSUE_TEMPLATE/bug.yml |
