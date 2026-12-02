# api-authentication Specification

## Purpose
Defines how the provisioning API decides who may call it: every provisioning route accepts only a caller that presents an active provisioning key, and every failure is reported as a JSON error.

## Requirements

### Requirement: Provisioning routes require an active provisioning key

The system SHALL answer every `/api/provisioning/*` request with status 401 and the body `{"error": "unauthorized"}` unless the request carries an `Authorization` header with the `Bearer` scheme and a key that is registered and not revoked. The scheme name SHALL be matched without regard to case. Authentication SHALL be checked before the request is acted on.

#### Scenario: No credentials

- **WHEN** a request to a provisioning route has no `Authorization` header
- **THEN** the response status is 401 and the body is `{"error": "unauthorized"}`

#### Scenario: Unknown key

- **WHEN** a request presents a bearer key that was never registered
- **THEN** the response status is 401 and the body is `{"error": "unauthorized"}`

#### Scenario: Revoked key

- **WHEN** a request presents a bearer key whose registration has been revoked
- **THEN** the response status is 401 and no account is read or changed

#### Scenario: Other authorization scheme

- **WHEN** a request presents a valid key under a scheme other than `Bearer`
- **THEN** the response status is 401

#### Scenario: Active key

- **WHEN** a request presents an active key as `Bearer <key>`, in any letter case of the word `Bearer`
- **THEN** the request is processed by the route it addressed

### Requirement: Provisioning errors are JSON

The system SHALL report every provisioning failure as a JSON object with a single `error` field holding a short message, using the status code that belongs to that failure.

#### Scenario: Refused request

- **WHEN** a provisioning call is refused with a status code and a message
- **THEN** the response has that status code and the body `{"error": "<message>"}`
