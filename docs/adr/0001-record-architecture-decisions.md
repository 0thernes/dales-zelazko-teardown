# 0001. Record architecture decisions

- Status: accepted
- Date: 2026-12-08
- Decider: Alexander S. Donahue (0thernes)

TODO(coordinator): this record was adapted from the Build Standard template by the scaffolding session; confirm that the owner accepts it, then remove this line.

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
