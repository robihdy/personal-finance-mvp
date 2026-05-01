# savings-goals Specification

## ADDED Requirements

### Requirement: Goal Definition
The system SHALL allow a user to define a savings goal with name, target amount, target date, and source account.

#### Scenario: Create goal
- **WHEN** a user creates a goal "Liburan Bali" with target IDR 10,000,000, target date 2026-12-31, source account "Tabungan BCA"
- **THEN** a `SavingsGoal` is persisted with status `active`

### Requirement: Manual Contribution
The system SHALL allow a user to record a contribution to a goal at any time.

#### Scenario: Record contribution
- **WHEN** a user records a contribution of IDR 500,000 to a goal
- **THEN** a `Contribution` record is created linked to the goal
- **AND** the goal's progress amount increases by IDR 500,000

### Requirement: Scheduled Auto-Contribution
The system SHALL allow a user to schedule a recurring auto-contribution from the source account.

#### Scenario: Auto-contribution on schedule
- **WHEN** the configured day of month arrives for an active auto-contribution
- **THEN** the daily Solid Queue job creates a `Contribution` record and a corresponding transaction
- **AND** the goal's progress is updated

#### Scenario: Insufficient balance
- **WHEN** the source account balance is below the contribution amount on the scheduled day
- **THEN** the contribution is skipped
- **AND** a `goal_contribution_skipped` notification is emitted

### Requirement: Pace Status
The system SHALL classify each active goal as `behind`, `on_track`, or `ahead` based on linear pace from goal creation to target date.

#### Scenario: On-track classification
- **WHEN** the current saved amount divided by the elapsed fraction of the goal duration is between 95% and 105% of target
- **THEN** the goal is classified `on_track`

#### Scenario: Behind classification
- **WHEN** the saved amount is below 95% of the linear pace
- **THEN** the goal is classified `behind`

#### Scenario: Ahead classification
- **WHEN** the saved amount is above 105% of the linear pace
- **THEN** the goal is classified `ahead`

### Requirement: Goal Completion
The system SHALL mark a goal `completed` when total contributions reach or exceed the target amount.

#### Scenario: Completion event
- **WHEN** a contribution causes total to reach target
- **THEN** the goal status is set to `completed`
- **AND** a `goal_completed` notification is emitted
- **AND** auto-contributions are paused
