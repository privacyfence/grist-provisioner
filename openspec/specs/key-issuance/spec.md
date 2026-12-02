# key-issuance Specification

## Purpose
Defines how a Grist API key is handed over for a linked account: a new managed key for a person without one, renewal of a managed key, and adoption of a key the person already has.

## Requirements

### Requirement: Issue a managed key to a person without a key

The system SHALL accept `POST /api/provisioning/accounts/{external_id}/key` and, when the linked Grist account has no API key (none, or an empty one), generate a new random key of 40 hexadecimal characters, store it as the account's key, record it as managed with an expiry 90 days from now, and answer status 201 with `key`, `managed` true, `key_id` and `expires_at`.

#### Scenario: New key

- **WHEN** an authorized caller requests a key for a linked account that has no API key
- **THEN** the response status is 201, `key` is 40 hexadecimal characters, `managed` is true, and `expires_at` is 90 days after the request

#### Scenario: Empty key counts as no key

- **WHEN** the account's stored key is an empty string
- **THEN** a new managed key is issued

#### Scenario: Key written by someone else at the same moment

- **WHEN** another party sets a key on the account between the check and the write
- **THEN** the provisioner's key is not written and the key now on the account is handed over as if it had been there already

### Requirement: Renew a managed key on every issue

When the account's current key is the one the provisioner issued and recorded, the system SHALL hand over the same key again, move its expiry to 90 days from now, and report `managed` true.

#### Scenario: Second request for a managed key

- **WHEN** a key is requested again for an account whose current key is its managed key
- **THEN** the response contains the same key, `managed` true, and an `expires_at` 90 days after this request

### Requirement: Adopt a key the person already has

When the account's current key was not issued by the provisioner, or no longer matches the key the provisioner issued, the system SHALL hand that key over unchanged, report `managed` false and `expires_at` 0, and stop treating any key of that account as managed. It SHALL NOT replace the key.

#### Scenario: Key made by the person

- **WHEN** a key is requested for an account that already has a key the provisioner did not issue
- **THEN** the response contains that key, `managed` false and `expires_at` 0

#### Scenario: Person replaced a managed key

- **WHEN** a key is requested for an account whose managed key was replaced by a different key in Grist
- **THEN** the replacement key is handed over as an adopted key and the managed record is removed

### Requirement: Identify a key without revealing it

The system SHALL report `key_id` as the first 12 hexadecimal characters of the SHA-256 of the key.

#### Scenario: Key id

- **WHEN** a key is handed over
- **THEN** `key_id` equals the first 12 characters of the key's SHA-256 digest

### Requirement: Refuse to issue in unsafe situations

The system SHALL answer status 404 with `not found` when the external id is not linked, or when its Grist account no longer exists (in which case the link is also removed); status 409 with `account is a Grist admin; connect it by hand` when the account is an install admin or special user; and status 403 with `account disabled` when the Grist account is disabled.

#### Scenario: Unlinked external id

- **WHEN** a key is requested for an external id that is not linked
- **THEN** the response status is 404 with the message `not found`

#### Scenario: Grist account removed

- **WHEN** the linked Grist account no longer exists
- **THEN** the response status is 404 with the message `not found` and the link is removed

#### Scenario: Disabled account

- **WHEN** the linked Grist account is disabled
- **THEN** the response status is 403 with the message `account disabled` and no key is written

#### Scenario: Admin account

- **WHEN** the linked account is an install admin
- **THEN** the response status is 409 with the message `account is a Grist admin; connect it by hand`

### Requirement: Change only the key column, and only when expected

The system SHALL write a new key only when the account's key is still empty, and SHALL clear a key only when it still equals the value the provisioner read. It SHALL NOT change any other column or table of Grist's database.

#### Scenario: Key already set

- **WHEN** a write is attempted for an account whose key is no longer empty
- **THEN** the stored key is left as it is
