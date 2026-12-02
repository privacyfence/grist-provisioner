# account-release Specification

## Purpose
Defines what happens when an external id is released: the link is removed and a managed key is deleted from Grist, while a key the person owns is left untouched.

## Requirements

### Requirement: Release removes the link

The system SHALL accept `DELETE /api/provisioning/accounts/{external_id}` and, for a linked external id, remove the link and any managed-key record of that account, then answer status 200 with `released` true and a `revoked` flag.

#### Scenario: Release a linked account

- **WHEN** an authorized caller releases a linked external id
- **THEN** the response status is 200 with `released` true, and the external id is no longer linked

#### Scenario: Unlinked external id

- **WHEN** the external id is not linked
- **THEN** the response status is 404 with the message `not found`

#### Scenario: Grist account already gone

- **WHEN** the linked Grist account no longer exists
- **THEN** the link is removed, `released` is true and `revoked` is false

### Requirement: Delete a managed key only while it is still current

The system SHALL clear the account's Grist API key on release, and report `revoked` true, only when that key is the managed key the provisioner issued. A key the person made, adopted keys, and a managed key the person has replaced SHALL be left in place, with `revoked` false.

#### Scenario: Managed key still current

- **WHEN** the account's current key is its managed key
- **THEN** the key is cleared in Grist and `revoked` is true

#### Scenario: Adopted key

- **WHEN** the account's key was adopted rather than issued
- **THEN** the key is left in Grist and `revoked` is false

#### Scenario: Managed key replaced by the person

- **WHEN** the person replaced the managed key with another key in Grist
- **THEN** the new key is left in Grist and `revoked` is false

### Requirement: A released person can be linked again

After a release, the system SHALL allow the same external id, or the same Grist account, to be linked again.

#### Scenario: Link after release

- **WHEN** an external id is released and then linked again with the same email
- **THEN** the link succeeds as a first link
