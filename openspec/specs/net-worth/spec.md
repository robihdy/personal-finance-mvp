# net-worth Specification

## ADDED Requirements

### Requirement: Daily Snapshot
The system SHALL create one `NetWorthSnapshot` per user per day.

#### Scenario: Daily job runs
- **WHEN** the daily snapshot job runs at the user's local midnight
- **THEN** a `NetWorthSnapshot` is created with `captured_on = today`, `assets_total` equal to the sum of positive-balance accounts plus manual assets, `liabilities_total` equal to the absolute sum of negative-balance and debt accounts

#### Scenario: Idempotency
- **WHEN** the snapshot job runs twice for the same user on the same day
- **THEN** only one snapshot row exists for that user and date

### Requirement: Net-Worth Chart
The system SHALL render a net-worth line chart on the dashboard.

#### Scenario: Twelve-month view
- **WHEN** a user views the net-worth chart with the default "last 12 months" range
- **THEN** the chart renders a daily line of net worth over the range
- **AND** assets and liabilities can be toggled as separate series

#### Scenario: Date-range change
- **WHEN** a user selects a different range (e.g. all time, year to date)
- **THEN** the chart re-queries snapshots and re-renders

### Requirement: Manual Asset
The system SHALL allow a user to record a manual valuation for non-tracked assets.

#### Scenario: Add property valuation
- **WHEN** a user adds a `ManualAsset` entry "Rumah Jakarta" valued IDR 1,500,000,000
- **THEN** subsequent snapshots include the manual asset in `assets_total`
- **AND** the manual asset can be revalued or removed at any time

#### Scenario: Revalue manual asset
- **WHEN** a user updates the value of a manual asset
- **THEN** subsequent snapshots reflect the new value
- **AND** prior snapshots are not retroactively rewritten
