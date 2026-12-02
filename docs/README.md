# Docs index

One row per doc. Open only the rows that match your task.

## Project

- [README](../README.md) - what the service does, deployment, configuration, key handling, messages and design decisions; read when you need behaviour, settings or the reasons behind a design choice.
- [Architecture](architecture.md) - the generated SysML diagram of the parts and their dependencies; read when you change module boundaries (generated from `sysml/model/`, never edit by hand).
- [Changelog](../CHANGELOG.md) - the released and unreleased changes; read when you add a user-visible change or prepare a release.

## Specs

- [Specs: provisioning-keys](../openspec/specs/provisioning-keys/spec.md) - how provisioning keys are created, listed, revoked and registered from a file; read when you change the key commands.
- [Specs: api-authentication](../openspec/specs/api-authentication/spec.md) - the authentication of every route; read when you change request authentication.
- [Specs: key-issuance](../openspec/specs/key-issuance/spec.md) - issuing and adopting a person's key; read when you change key creation.
- [Specs: key-expiry](../openspec/specs/key-expiry/spec.md) - the 90-day expiry of managed keys; read when you change expiry.
- [Specs: account-release](../openspec/specs/account-release/spec.md) - releasing an account and deleting its key; read when you change release.
- [Specs: account-linking](../openspec/specs/account-linking/spec.md) - linking an external id to a Grist account; read when you change upsert.
- [Specs: team-site-membership](../openspec/specs/team-site-membership/spec.md) - adding people to the team site; read when you change Grist account creation.
- [Specs: grist-schema-check](../openspec/specs/grist-schema-check/spec.md) - the start-up check of Grist's database shape and the one-column write rule; read when you change database access.
- [Specs: configuration](../openspec/specs/configuration/spec.md) - settings and their validation; read when you add or change a setting.
- [Specs: audit-log](../openspec/specs/audit-log/spec.md) - the JSON audit line written to standard output; read when you change logging.
- [Specs: health-and-status](../openspec/specs/health-and-status/spec.md) - the health route, the self route and the `check` command; read when you change them.
