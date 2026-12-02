# grist-schema-check Specification

## Purpose
Defines how the service protects Grist's home database: it checks that the database has the shape it supports, and it changes nothing except an account's API key column.

## Requirements

### Requirement: Refuse an unsupported Grist database

At `serve` and `check`, the system SHALL verify that Grist's home database has the `users` columns `id`, `api_key`, `disabled_at` and `type` and the `logins` columns `email` and `user_id`. When a column is missing it SHALL refuse to continue, write a message that names Grist 1.7 as the supported version and tells the operator to check `GRIST_HOME_DB` or update the provisioner, and exit with status 2.

#### Scenario: Supported database

- **WHEN** the database has all required columns
- **THEN** start-up continues

#### Scenario: Missing column

- **WHEN** a required column is missing from either table
- **THEN** the command exits with status 2 and the message names the supported Grist version and `GRIST_HOME_DB`

#### Scenario: Wrong file

- **WHEN** `GRIST_HOME_DB` points at a database without the tables
- **THEN** the command exits with status 2 and the same message

### Requirement: Find accounts by login email or id

The system SHALL look an account up by its login email, compared in lower case, or by its user id, joining the login to its user.

#### Scenario: Email in capitals

- **WHEN** an account is looked up with an email that differs from the stored one only in letter case
- **THEN** the account is found

### Requirement: Write only the API key

The system SHALL write to Grist's database only to set `users.api_key` where it is empty and to clear it where it equals an expected value. Each write SHALL run in its own transaction and SHALL report whether exactly one row changed.

#### Scenario: Set on an empty key

- **WHEN** the key is set for a user whose key is empty
- **THEN** one row changes and the write reports success

#### Scenario: Set on a non-empty key

- **WHEN** the key is set for a user who already has a key
- **THEN** nothing changes and the write reports failure

#### Scenario: Clear a key that has changed

- **WHEN** a clear is requested with a value that is not the current key
- **THEN** nothing changes and the write reports failure
