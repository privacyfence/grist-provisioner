# key-expiry Specification

## Purpose
Defines the periodic pass that removes managed Grist API keys once their expiry time has passed, so a key that is never renewed stops working.

## Requirements

### Requirement: Clear expired managed keys

The system SHALL clear the Grist API key of an account when the key is the managed key the provisioner issued and its expiry time is at or before the current time. A key whose expiry is still in the future SHALL be left in place.

#### Scenario: Expired managed key

- **WHEN** a managed key's expiry time has passed and the account's current key is that key
- **THEN** the key is cleared in Grist and the managed record is removed

#### Scenario: Not yet expired

- **WHEN** a managed key's expiry time is in the future
- **THEN** the key is left in place

#### Scenario: Renewed key

- **WHEN** a managed key was renewed by a new key request before the pass
- **THEN** its new expiry is in the future and the pass leaves it in place

### Requirement: Never clear a key the person owns

When an expired managed record no longer matches the account's current key, because the person replaced the key or removed it, the system SHALL leave the account's key unchanged and SHALL remove the stale managed record.

#### Scenario: Key replaced before expiry

- **WHEN** the account's current key differs from the expired managed key
- **THEN** the current key is left in place and the managed record is removed

### Requirement: Run the pass in the background while serving

While the service runs, the system SHALL run an expiry pass when it starts and again once an hour, and SHALL keep running after a failed pass.

#### Scenario: Failed pass

- **WHEN** an expiry pass fails with an error, such as a locked database
- **THEN** a line starting with `expiry pass failed (will retry):` is written to standard error and the next pass runs an hour later

#### Scenario: Passes do not overlap with requests

- **WHEN** an expiry pass runs while a key request for the same account is in progress
- **THEN** the two run one after the other, never at the same time
