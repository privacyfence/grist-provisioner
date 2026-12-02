# audit-log Specification

## Purpose
Defines the audit trail the service writes to standard output: one JSON line per account event, with identifiers only and never an email address or a key.

## Requirements

### Requirement: One JSON line per event

The system SHALL write one line of JSON to standard output, flushed at once, for each event listed in this capability. Every line SHALL hold `ts` (Unix time in seconds) and `event`, and the external id as `external_id`.

#### Scenario: Line shape

- **WHEN** an audited event happens
- **THEN** one line of JSON with `ts`, `event` and `external_id` is written to standard output

### Requirement: Events of the account lifecycle

The system SHALL write the event `link` when a new link is made, `issue` when a managed key is issued or renewed, `adopt` when an existing key is handed over, `release` when an external id is released, `expire` when an expired managed key is cleared, and `member` when a person is added to the team site. The events `link`, `issue`, `adopt`, `release` and `expire` SHALL also carry `grist_user_id`; `release` and `expire` SHALL carry `revoked`, a boolean saying whether a key was cleared.

#### Scenario: First link

- **WHEN** an external id is linked for the first time
- **THEN** a `link` line with the Grist user id is written

#### Scenario: Repeated link

- **WHEN** an already linked external id is sent again
- **THEN** no `link` line is written

#### Scenario: Managed key issued

- **WHEN** a new managed key is issued, or a managed key is renewed
- **THEN** an `issue` line is written

#### Scenario: Key adopted

- **WHEN** an existing key that was not issued by the service is handed over
- **THEN** an `adopt` line is written

#### Scenario: Release

- **WHEN** an external id is released
- **THEN** a `release` line is written with `revoked` true or false as the key was cleared or not

#### Scenario: Expiry

- **WHEN** the expiry pass clears a key
- **THEN** an `expire` line with `revoked` true is written, and none is written for a record that is only removed

#### Scenario: Team-site member added

- **WHEN** a person is added to the team site
- **THEN** a `member` line with the external id is written

### Requirement: Never log secrets or personal data

The system SHALL NOT write an email address, a Grist API key, a provisioning key or the boot key to the log.

#### Scenario: Line content

- **WHEN** any audited event is written
- **THEN** the line holds identifiers only
