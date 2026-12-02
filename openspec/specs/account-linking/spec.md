# account-linking Specification

## Purpose
Defines how a caller-chosen external id is linked to an existing Grist account by email, including every check made before a link is created and the summary that is returned.

## Requirements

### Requirement: Link an external id to a Grist account

The system SHALL accept `PUT /api/provisioning/accounts/{external_id}` with a JSON object body holding an `email`, and SHALL link the external id to the Grist account that has that email. The email SHALL be matched without regard to case. Only a Grist account of the normal login type SHALL be linkable.

#### Scenario: First link

- **WHEN** an authorized caller sends a valid external id and the email of an existing Grist account that is not linked yet
- **THEN** the response status is 200, the external id is linked to that account, and the body reports `external_id`, `user_id`, `disabled`, `has_key`, `managed`, `key_id` and `expires_at`

#### Scenario: Repeating the same link

- **WHEN** the same external id is sent again with the email of the account it is already linked to
- **THEN** the response status is 200, no second link is made, and the body describes the account as it is now

#### Scenario: Email in another letter case

- **WHEN** the email differs from the account's email only in letter case
- **THEN** the account is found and linked

#### Scenario: Disabled account

- **WHEN** the matching Grist account is disabled
- **THEN** the link is made and the body reports `disabled` as true

#### Scenario: Body is not a JSON object

- **WHEN** the request body is not valid JSON, or is JSON that is not an object
- **THEN** the response status is 400 with the message `bad request`

### Requirement: Validate the external id and the email

The system SHALL reject an external id that does not consist of 1 to 200 characters from letters, digits, `.`, `_`, `@` and `-` with status 400 and the message `bad external id`. It SHALL reject an email that is not 3 to 320 characters long with exactly one `@`, or is not a string, with status 400 and the message `bad email`.

#### Scenario: External id with a forbidden character

- **WHEN** the external id contains a character outside the allowed set
- **THEN** the response status is 400 with the message `bad external id`

#### Scenario: External id too long

- **WHEN** the external id is 201 characters long
- **THEN** the response status is 400 with the message `bad external id`

#### Scenario: Email with two at-signs

- **WHEN** the email contains more than one `@`
- **THEN** the response status is 400 with the message `bad email`

#### Scenario: Email missing

- **WHEN** the body has no `email`, or it is not a string
- **THEN** the response status is 400 with the message `bad email`

### Requirement: Restrict accounts to allowed email domains

When `PROVISIONER_ALLOWED_DOMAINS` lists any domain, the system SHALL refuse an email whose domain, compared in lower case, is not in the list, with status 403 and the message `account email domain is not allowed`. When the list is empty, every domain SHALL be accepted.

#### Scenario: Domain not listed

- **WHEN** domains are configured and the email's domain is not among them
- **THEN** the response status is 403 with the message `account email domain is not allowed`

#### Scenario: Domain listed in another letter case

- **WHEN** the email's domain matches a configured domain except for letter case
- **THEN** the email passes the domain check

#### Scenario: No domains configured

- **WHEN** no allowed domains are configured
- **THEN** an email of any domain passes the domain check

### Requirement: Never link the install admin or Grist's special users

The system SHALL refuse the email of the install admin (`GRIST_ADMIN_EMAIL`), the default user (`GRIST_DEFAULT_EMAIL`), the support address (`GRIST_SUPPORT_EMAIL`) and Grist's three special users (anonymous, everyone, thumbnail), compared without regard to case, with status 409 and the message `account is a Grist admin; connect it by hand`.

#### Scenario: Admin email

- **WHEN** the email equals the configured admin email in any letter case
- **THEN** the response status is 409 with the message `account is a Grist admin; connect it by hand` and no link is made

#### Scenario: Special user

- **WHEN** the email is one of Grist's special users
- **THEN** the response status is 409 with the same message

### Requirement: Report a missing Grist account

The system SHALL answer status 404 with the message `no Grist account for this email` when no Grist account has that email, or when the matching account is not a normal login account.

#### Scenario: Unknown email

- **WHEN** no Grist account has the email and the team site is not configured
- **THEN** the response status is 404 with the message `no Grist account for this email`

#### Scenario: Service account

- **WHEN** the email belongs to a Grist user that is not of the normal login type
- **THEN** the response status is 404 with the same message

### Requirement: Keep links one-to-one

The system SHALL refuse, with status 409 and the message `account is linked to another external id or email`, a request that would link an external id to a Grist account other than the one it is already linked to, or link a Grist account to a second external id.

#### Scenario: External id already linked elsewhere

- **WHEN** the external id is linked to one Grist account and the request names the email of a different account
- **THEN** the response status is 409 with the message `account is linked to another external id or email`

#### Scenario: Account already linked to another external id

- **WHEN** the account named by the email is linked to a different external id
- **THEN** the response status is 409 with the same message

### Requirement: Describe the account's key state

The system SHALL report in the link summary whether the account has a Grist API key (`has_key`), whether that key was issued by the provisioner and is still current (`managed`), a short identifier of the key (`key_id`, empty when there is no key), and the managed key's expiry time (`expires_at`, 0 when the key is not managed).

#### Scenario: Account without a key

- **WHEN** the linked account has no API key
- **THEN** the body reports `has_key` false, `managed` false, an empty `key_id` and `expires_at` 0

#### Scenario: Account with a key the person made

- **WHEN** the linked account has an API key that the provisioner did not issue
- **THEN** the body reports `has_key` true, `managed` false and `expires_at` 0
