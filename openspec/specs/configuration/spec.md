# configuration Specification

## Purpose
Defines the environment variables that configure the service, their defaults, and the checks made at start-up so that an unusable setup is refused with a message that names the fix.

## Requirements

### Requirement: Defaults for paths and listen address

The system SHALL use `/persist/home.sqlite3` for `GRIST_HOME_DB`, `/data/provisioner.sqlite3` for `PROVISIONER_STATE_DB`, `0.0.0.0` for `PROVISIONER_HOST` and 8485 for `PROVISIONER_PORT` when the variables are not set.

#### Scenario: Nothing set except the admin email

- **WHEN** only an admin email is configured
- **THEN** the service reads Grist's home database at its default path, keeps its own data at its default path, and listens on the default address and port

### Requirement: Valid listen port

The system SHALL refuse a `PROVISIONER_PORT` that is not a whole number from 1 to 65535, with the message `PROVISIONER_PORT must be a number from 1 to 65535` and exit status 2.

#### Scenario: Port out of range

- **WHEN** the port is 0 or 65536
- **THEN** the service exits with status 2 and the message above

#### Scenario: Port not a number

- **WHEN** the port is not numeric
- **THEN** the service exits with status 2 and the message above

### Requirement: An admin address is required

The system SHALL refuse to start unless `GRIST_ADMIN_EMAIL` or `GRIST_DEFAULT_EMAIL` is set to a non-blank value, with a message asking for the same value as Grist's, and exit status 2. The support address SHALL default to Grist's default support address when `GRIST_SUPPORT_EMAIL` is not set.

#### Scenario: Neither set

- **WHEN** both variables are empty or blank
- **THEN** the service exits with status 2 and the message asks to set one of them

#### Scenario: Only the default email set

- **WHEN** only `GRIST_DEFAULT_EMAIL` is set
- **THEN** the configuration is accepted

### Requirement: Allowed domains

The system SHALL read `PROVISIONER_ALLOWED_DOMAINS` as comma-separated domains, trimmed, lower-cased, with empty entries dropped.

#### Scenario: Mixed entries

- **WHEN** the value has spaces, capital letters and empty entries
- **THEN** the allowed domains are the trimmed, lower-case, non-empty entries

### Requirement: Provisioning key name

The system SHALL accept a `PROVISIONER_KEY_NAME` of 1 to 100 characters after trimming and SHALL otherwise refuse it with the message `PROVISIONER_KEY_NAME must be 1 to 100 characters` and exit status 2.

#### Scenario: Empty name

- **WHEN** the name is blank
- **THEN** the service exits with status 2 and the message above

### Requirement: Team-site settings are all or nothing

The system SHALL require `PROVISIONER_GRIST_URL`, `PROVISIONER_GRIST_TEAM_SITE` and `PROVISIONER_GRIST_BOOT_KEY_FILE` to be set together or not at all, and SHALL refuse a partial set with a message naming all three and exit status 2.

#### Scenario: Only the address set

- **WHEN** only the Grist address is set
- **THEN** the service exits with status 2 and the message asks to set all three or none

### Requirement: Valid Grist address

The system SHALL accept a Grist address only with the `http` or `https` scheme and a host, with a valid port if any, and with no user name, password, path, query or fragment. A single trailing slash SHALL be ignored. Otherwise it SHALL exit with status 2 and the message `PROVISIONER_GRIST_URL must be an http:// or https:// address with no user name, path, query or fragment`.

#### Scenario: Address with a path

- **WHEN** the address has a path, query or fragment
- **THEN** the service exits with status 2 and the message above

#### Scenario: Address with a user name

- **WHEN** the address contains credentials
- **THEN** the service exits with status 2 and the message above

#### Scenario: Wrong scheme

- **WHEN** the address uses a scheme other than `http` or `https`
- **THEN** the service exits with status 2 and the message above

### Requirement: Valid team site

The system SHALL accept a team site only when it consists of 1 to 100 characters from lower-case letters, digits and `-`, and SHALL otherwise exit with status 2 and the message `PROVISIONER_GRIST_TEAM_SITE must match [a-z0-9-]{1,100}`.

#### Scenario: Upper-case site

- **WHEN** the site contains an upper-case letter
- **THEN** the service exits with status 2 and the message above

### Requirement: Readable boot key

The system SHALL read the boot key from `PROVISIONER_GRIST_BOOT_KEY_FILE`, trimmed, and SHALL refuse a file that cannot be read, with a message starting `PROVISIONER_GRIST_BOOT_KEY_FILE cannot be read`, or that is empty, with the message `PROVISIONER_GRIST_BOOT_KEY_FILE is empty`, each with exit status 2. The boot key SHALL NOT appear when the settings are printed.

#### Scenario: Missing file

- **WHEN** the boot key file does not exist
- **THEN** the service exits with status 2 and a message that the file cannot be read

#### Scenario: Empty file

- **WHEN** the boot key file holds only whitespace
- **THEN** the service exits with status 2 and a message that the file is empty

### Requirement: Team role

The system SHALL give new team members the role in `PROVISIONER_GRIST_TEAM_ROLE`, which defaults to `editors` and MUST be `editors`, `viewers` or `members`; any other value SHALL be refused with the message `PROVISIONER_GRIST_TEAM_ROLE must be editors, viewers or members` and exit status 2.

#### Scenario: Default role

- **WHEN** the team site is configured and no role is set
- **THEN** new members get the `editors` role

#### Scenario: Unknown role

- **WHEN** the role is `owners`
- **THEN** the service exits with status 2 and the message above

### Requirement: Domains are required with the team site

The system SHALL refuse to start with the team site configured and no allowed domains, with a message asking to set `PROVISIONER_ALLOWED_DOMAINS` and exit status 2, because the service would then create accounts.

#### Scenario: Team site without domains

- **WHEN** the team-site settings are complete and no domains are listed
- **THEN** the service exits with status 2 and the message asks to set the allowed domains

### Requirement: Configuration errors stop the CLI commands that need it

The `serve` and `check` commands SHALL print a configuration or schema error to standard error and exit with status 2 without starting the service.

#### Scenario: Invalid configuration on check

- **WHEN** `check` is run with an invalid setting
- **THEN** the message is written to standard error and the exit status is 2
