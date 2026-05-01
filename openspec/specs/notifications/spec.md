# notifications Specification

## ADDED Requirements

### Requirement: Notification Kinds
The system SHALL support the following notification kinds: `budget_threshold`, `bill_reminder`, `goal_milestone`, `goal_completed`, `goal_contribution_skipped`, `monthly_summary`.

### Requirement: Multi-Channel Delivery
The system SHALL deliver notifications through email and an in-app inbox.

#### Scenario: In-app delivery
- **WHEN** a notification is created
- **THEN** a `Notification` record is persisted
- **AND** the inbox badge updates in real time via Turbo Stream

#### Scenario: Email delivery
- **WHEN** a notification of a kind enabled for email by user preference is created
- **THEN** an Action Mailer job is enqueued to send the email
- **AND** the notification's `delivered_at` is set when the email send succeeds

### Requirement: User Preferences
The system SHALL allow each user to enable or disable each notification kind per channel.

#### Scenario: Disable email for budget threshold
- **WHEN** a user disables the email channel for `budget_threshold`
- **THEN** subsequent budget threshold notifications are still recorded in-app but no email is sent

### Requirement: Daily Digest
The system SHALL offer a per-user "daily digest" mode that batches non-urgent notifications into one email.

#### Scenario: Digest enabled
- **WHEN** a user has digest mode on and three eligible notifications are created in a day
- **THEN** no individual emails are sent
- **AND** a single digest email is sent at the user's configured digest hour

#### Scenario: Urgent bypass
- **WHEN** a `bill_reminder` for a bill due in less than 24 hours is created
- **THEN** the email is sent immediately regardless of digest mode

### Requirement: Read State
The system SHALL track read state per notification.

#### Scenario: Mark as read
- **WHEN** a user opens an in-app notification
- **THEN** `read_at` is set
- **AND** the unread count decreases
