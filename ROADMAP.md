# Roadmap

TODO(fill): owner decides the roadmap. The items under Now and Next are proposals taken from the open core items in docs/standard-applicability.md, not decisions by the owner; confirm, reorder or replace them.

## Now

- Run `just reproduce` on a clean clone, one Lean process at a time, and commit evidence/replay.log and evidence/axioms.log from that run.
- Fill CLAIMS.md: every claim of the README and the paper, each with its evidence level, command, test and refutation condition.
- Fill README.md and REPLICATION.md from real runs only (LIMITATIONS.md is filled).

## Next

- A replication of the headline results on a second machine, recorded in REPLICATION.md.
- The paper in paper/, checked against docs/paper-requirements.md before any DOI or paper release.

## Later

- Publication of the repository, a first tagged release, an archived copy (DOI, SWHID), once the owner approves.

## Not planned

- Branch protection, required checks, PR templates, signing requirements or anything else that gates a commit or push.
- Edits to the verbatim upstream files in lean/Upstream/, lean/OMAStatements/ and upstream/.
