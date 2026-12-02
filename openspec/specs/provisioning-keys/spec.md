# provisioning-keys Specification

## Purpose
Defines how provisioning keys, the credentials PrivacyFence presents to the API, are created, listed, revoked and registered from a file, and how only their hashes are kept.

## Requirements

### Requirement: Create a provisioning key

The `create-key --name NAME` command SHALL create a key starting with `gristprov_`, print it once on its own line of standard output, and write a reminder to store it to standard error. Only the key's SHA-256 SHALL be stored.

#### Scenario: Create

- **WHEN** an operator runs `create-key --name privacyfence`
- **THEN** one line starting with `gristprov_` is printed to standard output, the reminder goes to standard error, and the key is accepted by the API

#### Scenario: Name required

- **WHEN** `create-key` is run without `--name`
- **THEN** the command fails with a usage error

#### Scenario: Key not recoverable

- **WHEN** a key has been created
- **THEN** the key itself is stored nowhere and cannot be shown again

### Requirement: List provisioning keys

The `list-keys` command SHALL print one tab-separated line per key, in creation order, with its id, name, creation time and revocation time, showing `-` for a key that is not revoked.

#### Scenario: Active and revoked keys

- **WHEN** one key is active and one is revoked
- **THEN** the active key's line shows `-` as its revocation time and the revoked key's line shows a time

### Requirement: Revoke a provisioning key

The `revoke-key ID` command SHALL revoke the active key with that id, so the API refuses it from then on. When no active key has that id, it SHALL write `no active key with id <ID>` to standard error and exit with status 2.

#### Scenario: Revoke

- **WHEN** an operator revokes an active key
- **THEN** a request presenting that key is answered with 401

#### Scenario: Already revoked or unknown

- **WHEN** the id belongs to a revoked key, or to no key
- **THEN** the command writes `no active key with id <ID>` to standard error and exits with status 2

### Requirement: Register a key from a file at start

When `PROVISIONER_KEY_FILE` is set, `serve` SHALL read the key from the file at every start and register it under the name `PROVISIONER_KEY_NAME` (default `key-file`), storing only its SHA-256. The key SHALL start with `gristprov_` and be at least 42 characters long.

#### Scenario: New key in the file

- **WHEN** the service starts with a key in the file that is not registered
- **THEN** the key is registered, any earlier active key of the same name is revoked, and a line saying it was registered is written to standard error

#### Scenario: Same key at the next start

- **WHEN** the service starts again with the same, still active key in the file
- **THEN** nothing changes and no registration line is written

#### Scenario: Malformed key

- **WHEN** the file's key does not start with `gristprov_` or is shorter than 42 characters
- **THEN** the service does not start and exits with status 2, naming the key file in its message

#### Scenario: Revoked key in the file

- **WHEN** the file holds a key that has been revoked
- **THEN** the service does not start and exits with status 2 with a message asking for a new key

#### Scenario: Unreadable file

- **WHEN** the file cannot be read
- **THEN** the service does not start and exits with status 2 with a message that the key file cannot be read
