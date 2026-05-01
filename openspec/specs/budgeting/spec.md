# budgeting Specification

## ADDED Requirements

### Requirement: Budget Definition
The system SHALL allow a user to define a budget by category, period, and amount.

#### Scenario: Create monthly budget
- **WHEN** a user creates a budget for category "Makanan & Minuman" with period `monthly` and amount IDR 2,000,000
- **THEN** a `Budget` record is created
- **AND** a `BudgetPeriod` is materialized for the current month

#### Scenario: Period choice
- **WHEN** a user creates a budget
- **THEN** the period selector offers `weekly`, `monthly`, and `yearly`

### Requirement: Period Materialization
The system SHALL materialize a `BudgetPeriod` row for each active budget at the start of each period.

#### Scenario: Monthly rollover at period start
- **WHEN** a new month begins
- **THEN** the daily Solid Queue job creates a new `BudgetPeriod` for every active monthly budget
- **AND** the prior period is closed

### Requirement: Spent Computation
The system SHALL compute spent amount per period as the sum of expense transactions whose category matches the budget's category and whose `occurred_on` falls within the period.

#### Scenario: Display progress
- **WHEN** a user views the budget overview
- **THEN** each budget shows spent / amount and a progress bar
- **AND** transfers and income transactions are excluded from spent

### Requirement: Rollover Policies
The system SHALL support three rollover policies: `none`, `surplus_only`, `surplus_and_deficit`.

#### Scenario: Surplus rollover
- **WHEN** a budget with `surplus_only` ends a period with IDR 200,000 unspent
- **THEN** the next period's effective amount is `amount + 200,000`

#### Scenario: Deficit rollover
- **WHEN** a budget with `surplus_and_deficit` ends a period IDR 100,000 over
- **THEN** the next period's effective amount is `amount − 100,000`

#### Scenario: No rollover
- **WHEN** a budget with policy `none` ends any period
- **THEN** the next period's effective amount equals the configured amount, regardless of prior surplus or deficit

### Requirement: Threshold Alerts
The system SHALL emit notifications when spending crosses 80% and 100% of the budget for the current period.

#### Scenario: 80% threshold
- **WHEN** a transaction is recorded that pushes spent from below 80% to at or above 80%
- **THEN** a `budget_threshold` notification is enqueued for the user
- **AND** the notification fires only once per period per threshold

#### Scenario: 100% threshold
- **WHEN** a transaction pushes spent from below 100% to at or above 100%
- **THEN** a separate `budget_threshold` notification is enqueued indicating the breach
