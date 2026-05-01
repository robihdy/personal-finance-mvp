# user-accounts Specification

## ADDED Requirements

### Requirement: User Registration
The system SHALL allow new users to register with an email address and a password.

#### Scenario: Successful registration
- **WHEN** a user submits a unique email and a password meeting the strength policy
- **THEN** a `User` record is created in unverified state
- **AND** a verification email containing a single-use token is sent
- **AND** the user is redirected to a "check your email" page

#### Scenario: Duplicate email
- **WHEN** a user submits an email already in use
- **THEN** the system returns a generic "registration failed" error without confirming whether the email exists
- **AND** no account is created

#### Scenario: Weak password
- **WHEN** a user submits a password with a `zxcvbn` score below 3
- **THEN** the system returns a validation error specifying the strength shortfall
- **AND** no account is created

### Requirement: Email Verification
The system SHALL require email verification before allowing access to financial data.

#### Scenario: Valid token
- **WHEN** a user clicks a verification link with a valid, unexpired token
- **THEN** the user's `verified_at` timestamp is set
- **AND** the user is logged in and redirected to onboarding

#### Scenario: Expired token
- **WHEN** a user clicks a link with a token older than 24 hours
- **THEN** the system returns an "expired" error
- **AND** offers to resend the verification email

### Requirement: Authentication
The system SHALL authenticate users by email and password and maintain a session.

#### Scenario: Successful login
- **WHEN** a verified user submits the correct email and password
- **THEN** a session is created
- **AND** the user is redirected to the dashboard

#### Scenario: Failed login rate limit
- **WHEN** a single IP submits 10 failed login attempts within 5 minutes
- **THEN** subsequent login attempts from that IP return HTTP 429 for 15 minutes

### Requirement: Password Reset
The system SHALL allow users to reset a forgotten password via email.

#### Scenario: Reset request
- **WHEN** a user submits an email on the password-reset page
- **THEN** the system sends a reset email if the account exists
- **AND** returns the same response regardless of whether the email matches an account

#### Scenario: Reset completion
- **WHEN** a user submits a new password with a valid, unexpired reset token
- **THEN** the password is updated
- **AND** all existing sessions for the user are invalidated

### Requirement: User Profile
The system SHALL allow users to view and edit their profile, including display name, avatar, timezone, locale, and primary currency.

#### Scenario: Profile update
- **WHEN** a user submits a valid profile update
- **THEN** the changes are persisted
- **AND** subsequent UI rendering uses the updated timezone and locale

### Requirement: Onboarding
The system SHALL guide first-time users through a setup wizard.

#### Scenario: First login after verification
- **WHEN** a user reaches the dashboard for the first time
- **THEN** the system redirects to a wizard that captures (1) primary currency, (2) first financial account, (3) category template choice
- **AND** marks onboarding complete only after all three steps are answered

### Requirement: Account Deletion
The system SHALL allow users to delete their account and SHALL offer a 30-day recovery window.

#### Scenario: Deletion initiated
- **WHEN** a user confirms deletion in settings
- **THEN** the account is marked `deletion_requested_at`
- **AND** access is immediately suspended
- **AND** a final data export ZIP is emailed within 24 hours

#### Scenario: Deletion finalized
- **WHEN** 30 days pass since `deletion_requested_at` without recovery
- **THEN** all user-owned records are hard-deleted from the database
- **AND** an anonymized analytics record is retained
