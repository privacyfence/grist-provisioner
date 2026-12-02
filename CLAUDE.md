# grist-provisioner

A small service next to a self-hosted grist-core that gives PrivacyFence each person's Grist API key, behind a scoped provisioning key.
It reads and writes `users.api_key` in Grist's home database (SQLite) directly and never calls PrivacyFence.

## Layout

- `src/grist_provisioner/`: the service (Starlette app, CLI, state, config).
- `tests/`: unit tests; `tests/real_grist/` runs against a real grist-core container.
- `openspec/specs/`: the behaviour specs, one per capability.
- `docs/README.md`: the docs index.

## Commands

- `pip install -e ".[test,dev]"`: install with the test and dev tools.
- `python3 -m pytest tests -q -m "not real_grist"`: the fast tests.
- `ruff check .`, `python3 -m mypy src`, `bandit -q -r src`: lint, types, security scan.
- The full gate adds `--cov=grist_provisioner --cov-branch --cov-fail-under=100` to the tests.

## Rules

- The provisioner writes only `users.api_key`, with `WHERE api_key IS NULL` (set) or `WHERE api_key = ?` (clear).
- It never writes `users` or `logins` rows; accounts are created through Grist's API.
- Coverage stays at 100% (lines and branches).
- Never push a release tag from a session; releases go through `.github/workflows/release.yml`.

## Docs

Open [docs/README.md](docs/README.md) first, then only the rows that match your task.
