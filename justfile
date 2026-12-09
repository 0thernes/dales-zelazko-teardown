# Task runner (https://just.systems). Run `just` to list recipes.
# Every recipe delegates to a plain script, so nothing here is required: bash scripts/dev.sh <command> works too.
# No recipe installs git hooks or gates a commit or push. Lean recipes run one Lean process at a time.

set shell := ["bash", "-euo", "pipefail", "-c"]
set windows-shell := ["bash", "-euo", "pipefail", "-c"]

# List recipes
default:
    @just --list

# Install the pinned Lean toolchain (elan), fetch the Mathlib cache, install the Python test packages
setup:
    bash scripts/dev.sh setup

# Build the Lean workspace in lean/ (OMAStatements, Upstream, DZTeardown)
build:
    bash scripts/dev.sh build

# Kernel replay and axiom check of the upstream proof, then the Python tests in experiments/
test:
    bash scripts/dev.sh test

# Build our own theorems and check their axioms (writes evidence/axioms.log)
axioms:
    bash scripts/dev.sh axioms

# Python tests in experiments/ only
experiments:
    bash scripts/dev.sh experiments

# Linters (report-only)
lint:
    bash scripts/dev.sh lint

# Prints that no benchmarks apply (the project states no speed or efficiency claim)
bench:
    bash scripts/dev.sh bench

# Build paper/main.tex with tectonic into paper/build/
paper:
    bash scripts/dev.sh paper

# Clean replay end to end into evidence/ (removes lean/.lake/build first; keeps the Mathlib cache)
reproduce:
    bash scripts/dev.sh reproduce

# Score this repo against the Build Standard (report-only; writes audit.json)
audit *ARGS:
    bash scripts/audit-repo.sh --json audit.json {{ARGS}}

# Regenerate llms-full.txt from AGENTS.md and docs/build-standard.md
llms:
    bash scripts/dev.sh llms

# Show which parts of the stack scripts/dev.sh detects
detect:
    bash scripts/dev.sh detect

# Release: bump VERSION, CITATION.cff and codemeta.json, commit, tag vX.Y.Z; push only if a remote named origin exists
release VERSION:
    bash scripts/dev.sh release {{VERSION}}

# Push an offsite mirror (add a private remote named backup first)
mirror:
    git push backup --mirror

# Remove build output (lean/.lake/build, paper/build, Python caches)
clean:
    bash scripts/dev.sh clean
