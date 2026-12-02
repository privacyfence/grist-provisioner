# health-and-status Specification

## Purpose
Defines the routes and command an operator uses to see that the service is alive and correctly set up: the health route, the self route and the `check` command.

## Requirements

### Requirement: Health route without authentication

The system SHALL answer `GET /healthz` with status 200 and the plain text `ok`, without requiring a key.

#### Scenario: No key

- **WHEN** `GET /healthz` is requested with no credentials
- **THEN** the response status is 200 and the body is `ok`

### Requirement: Self route

The system SHALL answer `GET /api/provisioning/self` for an authorized caller with the name of the service and the number of linked accounts.

#### Scenario: Authorized

- **WHEN** an authorized caller requests the self route
- **THEN** the body names the service `grist-provisioner` and reports `accounts` as the number of links

#### Scenario: Unauthorized

- **WHEN** the caller presents no valid key
- **THEN** the response status is 401

### Requirement: Unknown routes

The system SHALL answer a request to any route it does not serve with a plain-text status 404.

#### Scenario: Unknown path

- **WHEN** a path that is not served is requested
- **THEN** the response status is 404 and the body is plain text, not JSON

### Requirement: Check command

The `check` command SHALL validate the configuration and Grist's database schema, and, when the team site is configured, the team-site connection. On success it SHALL print `ok: <N> Grist users, <M> linked` and, with the team site configured, a line `team site: <site>`, then exit with status 0. It SHALL change nothing.

#### Scenario: Healthy setup

- **WHEN** everything is configured correctly
- **THEN** the output is `ok: <N> Grist users, <M> linked` with the counts of Grist users and linked accounts, and the exit status is 0

#### Scenario: Team site configured

- **WHEN** the team site is configured and reachable
- **THEN** the output also has a line naming the team site

#### Scenario: Problem found

- **WHEN** the configuration, the schema or the team-site connection fails
- **THEN** the message is written to standard error and the exit status is 2

### Requirement: Command line

The system SHALL offer the commands `serve`, `create-key`, `list-keys`, `revoke-key` and `check`, and SHALL require one of them.

#### Scenario: No command

- **WHEN** the program is run without a command
- **THEN** it prints a usage message and exits with a non-zero status

#### Scenario: Serve

- **WHEN** `serve` is run with a valid setup
- **THEN** the HTTP service starts on the configured address and port
