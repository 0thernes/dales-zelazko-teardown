# 0001. Record architecture decisions

- Status: proposed
- Date: 2026-12-08
- Decider: Alexander Stephen Donahue (0thernes)

TODO(fill): owner decides whether to accept this record. The scaffolding session adapted it from the Build Standard template; the owner has not decided yet, so the status is proposed. When the owner decides, change the status here and in docs/adr/README.md.

## Context

Design choices get forgotten or silently undone, especially across many AI agent sessions working on the same repository. We need a cheap, durable record of why things are the way they are.

## Decision

Record each significant decision as a numbered Markdown file in docs/adr/: context, decision, alternatives considered, consequences, status.

## Alternatives considered

- Comments in code: scattered, easy to lose.
- A wiki: lives outside the repository and drifts from the code.

## Consequences

- Agents and humans read docs/adr/ before changing the layout, the toolchain pins or the checking scripts.
- Reversing a decision requires a new ADR that supersedes the old one.
