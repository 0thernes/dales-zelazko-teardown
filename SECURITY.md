# Security policy

## Supported versions

No release has been made yet: version 0.1.0 in VERSION is not tagged. From the first release on:

| Version | Supported |
|---|---|
| latest release | yes |
| older releases | no, upgrade to the latest |

## What counts as a security issue here

- Anything that makes scripts/replay.sh or scripts/check_axioms.sh report a pass for a proof that does not hold, or hides a non-standard axiom from them.
- Code in the Lean files that runs during elaboration and does something other than check proofs (the build executes such code; see [docs/threat-model.md](docs/threat-model.md)).
- Secrets, tokens or personal data committed to the repository.

## Reporting a vulnerability

Please do not open a public issue. Use GitHub private vulnerability reporting: https://github.com/0thernes/dales-zelazko-teardown/security/advisories/new

TODO(fill): the link above works only after the owner publishes the repository and switches on private vulnerability reporting in its settings; check that it opens the form then.

Include the affected commit or version, reproduction steps and impact. This is a one-person project, so fixes ship on a best-effort basis; you will be credited unless you ask not to be.

TODO(fill): owner decides the acknowledgement time for reports. Proposal: within 7 days, the template's default.

The threat model is in [docs/threat-model.md](docs/threat-model.md).
