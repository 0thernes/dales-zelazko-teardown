# Contributing to dales-zelazko-teardown

This is a one-person research project, run lean. It is private and unreleased; the parts below that mention issues and CI apply once the repository is on GitHub.

## Workflow

- Work goes straight to `main`. There are no pull-request gates, required checks, hooks or signing requirements, and none will be added. Commits and tags are not signed.
- The CI workflow (.github/workflows/ci.yml) runs on every push to `main` once the repository has a GitHub remote. It is informational: a red run is a finding to fix in a follow-up commit, never a barrier.
- Outside contributions: open an issue first (bug, feature or question form). Small fixes can be sent as a patch or fork link in the issue.
- Posts and replies on Lean Zulip, GitHub, and to editors or reviewers are written by the owner in his own words. Agents may check facts and links in them but never draft them for posting (sources quoted in [docs/paper-requirements.md](docs/paper-requirements.md)).

## Setup and commands

```bash
just setup    # elan installs the pinned Lean toolchain; Mathlib cache; Python test packages
just build    # lake build inside lean/
just test     # kernel replay, axiom check, Python tests
just axioms   # build our own theorems and check their axioms
just lint     # linters, report-only
just audit    # score the repo against the Build Standard
```

Without `just`, run `bash scripts/dev.sh <command>` with the same command names. Quote paths: the working copy path may contain spaces.

## Rules for the Lean workspace

- Never edit the verbatim upstream files in lean/Upstream/, lean/OMAStatements/ and upstream/. Their SHA-256 hashes are in evidence/upstream.sha256, and scripts/replay.sh stops if they differ.
- Never run the upstream shell scripts (upstream/pr/tools_check.sh).
- Run one Lean process that imports Mathlib at a time: on Windows each one committed up to 9.0 GB (most 7.6 to 9.0 GB) of memory on
  2026-12-09 (evidence/memory-samples.log).
- Our own theorems go in lean/DZTeardown/. Give every headline theorem a `#print axioms` line in lean/Audit/Axioms.lean or lean/Audit/AxiomsExtras.lean, so that `just axioms` checks it, and import its module from the root module lean/DZTeardown.lean so that `lake build DZTeardown` builds it.
- No `sorry`, `admit`, `native_decide` or custom `axiom` in lean/DZTeardown/ or lean/Audit/ (scripts/check_axioms.sh reports any).

## Expectations

- Every claim in the README, the docs or the paper has a row in [CLAIMS.md](CLAIMS.md) with its evidence level, a command and a test.
- Every behavior change comes with a test; every fixed bug gets a regression test named after its issue.
- Update [CHANGELOG.md](CHANGELOG.md) under Unreleased in the same commit.
- Commit messages are short and imperative (for example `fix: reject a missing hash entry`).
- Classify each finding as exactly one of bug, error, issue, problem, concern, dilemma, conflict, gap, hole or blindspot (definitions in [AGENTS.md](AGENTS.md)).

AI agents: read [AGENTS.md](AGENTS.md) first.
