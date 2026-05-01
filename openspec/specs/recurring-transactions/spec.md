# recurring-transactions Specification

## ADDED Requirements

### Requirement: Recurring Definition
The system SHALL allow a user to define a recurring transaction with cadence, amount, account, category, and optional end date.

#### Scenario: Monthly subscription
- **WHEN** a user creates a recurring transaction for Netflix at IDR 186,000, monthly, every 5th
- **THEN** a `RecurringTransaction` record is persisted with `next_run_on` set to the upcoming 5th

#### Scenario: Custom cadence
- **WHEN** a user creates a recurring transaction with cadence "every 14 days"
- **THEN** the system stores the interval and computes `next_run_on` accordingly

### Requirement: Materialization
The system SHALL materialize a real `Transaction` from a recurring template on or before its `next_run_on` date.

#### Scenario: Materialization on due date
- **WHEN** the daily Solid Queue job runs and a recurring's `next_run_on` is today or earlier
- **THEN** a `Transaction` is created with attributes copied from the template
- **AND** `next_run_on` is advanced by the cadence
- **AND** the transaction is linked back to the template via `recurring_transaction_id`

#### Scenario: End date reached
- **WHEN** advancing `next_run_on` would exceed `end_on`
- **THEN** the recurring transaction is marked `completed`
- **AND** no further transactions are materialized

### Requirement: Bill Reminders
The system SHALL emit a notification N days before a recurring transaction's `next_run_on`, where N is configurable per series (default 3 days).

#### Scenario: Three-day reminder
- **WHEN** the daily job sees a recurring with reminder offset 3 and `next_run_on` 3 days from now
- **THEN** a `bill_reminder` notification is emitted with the upcoming amount and date

#### Scenario: Reminder idempotency
- **WHEN** the daily job runs twice on the same day
- **THEN** at most one reminder notification per recurring per upcoming due is emitted

### Requirement: Quick Actions
The system SHALL allow a user to skip the next occurrence or pause a series.

#### Scenario: Skip next
- **WHEN** a user selects "skip next" on a recurring transaction
- **THEN** `next_run_on` is advanced by one cadence without creating a transaction

#### Scenario: Pause series
- **WHEN** a user pauses a recurring transaction
- **THEN** materialization stops until the user resumes
- **AND** the series can be resumed at any time, advancing `next_run_on` to the next future occurrence
