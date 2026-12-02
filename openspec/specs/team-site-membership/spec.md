# team-site-membership Specification

## Purpose
Defines the optional behaviour that adds a person to Grist's team site, through Grist's own API and the install's boot key, the first time their external id is linked, so that Grist creates the account.

## Requirements

### Requirement: Team-site membership is optional

The system SHALL call Grist's API only when the Grist address, the team site and the boot key file are all configured. When they are not configured, the system SHALL never call Grist's API and SHALL NOT create accounts.

#### Scenario: Not configured

- **WHEN** a person with no Grist account is linked and the team site is not configured
- **THEN** no call is made to Grist's API and the response is 404 with the message `no Grist account for this email`

### Requirement: Add a first-time person to the team site

When the team site is configured and the external id is not linked yet, the system SHALL, after the id, email, domain and admin checks have passed and before looking the account up, read the team site's member list from Grist and, unless the email already has access, add it with the configured role. The email comparison SHALL ignore letter case.

#### Scenario: New person

- **WHEN** a first-time external id is linked with an email that is not a member of the team site
- **THEN** the email is added to the team site with the configured role, and the account lookup then finds the account Grist created

#### Scenario: Existing member

- **WHEN** the email already has access to the team site
- **THEN** no change is sent to Grist and the member's role is not changed

#### Scenario: Entry without access

- **WHEN** the member list holds the email with no access level
- **THEN** the email is added with the configured role

### Requirement: Call Grist only for people not yet linked

The system SHALL NOT call Grist's API when the external id is already linked, so that an outage of Grist blocks only first-time provisioning.

#### Scenario: Linked person while Grist is down

- **WHEN** an already linked external id is sent again and Grist's API cannot be reached
- **THEN** the request succeeds without any call to Grist's API

### Requirement: Report a failed team-site call

When Grist refuses a call, does not answer within 5 seconds, cannot be reached, or answers with unexpected data, the system SHALL answer status 502 with the message `could not add the account to the Grist team site`, without including the boot key or Grist's response in the message, and SHALL NOT link the external id.

#### Scenario: Grist refuses

- **WHEN** Grist answers the member list or the add call with an error status
- **THEN** the response status is 502 with the message `could not add the account to the Grist team site`

#### Scenario: Grist unreachable

- **WHEN** the connection to Grist fails or times out
- **THEN** the response status is 502 with the same message

### Requirement: Protect the boot key

The system SHALL send the boot key in the `x-boot-key` header only to the configured Grist address, SHALL NOT use any proxy for that call, and SHALL NOT follow a redirect.

#### Scenario: Redirect

- **WHEN** Grist answers a call with a redirect
- **THEN** the redirect is not followed and the call fails as a refused call

### Requirement: Check the team site on demand

The `check` command SHALL read the team site's member list with the boot key, and SHALL fail with a message when Grist answers with an error status (`Grist answered <status>`) or cannot be reached (`Grist is not reachable`).

#### Scenario: Check reaches Grist

- **WHEN** the team site is configured and Grist answers the member list
- **THEN** `check` reports the team site and exits with status 0

#### Scenario: Check cannot reach Grist

- **WHEN** Grist cannot be reached
- **THEN** `check` writes `Grist is not reachable` to standard error and exits with status 2
