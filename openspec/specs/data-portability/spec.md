# data-portability Specification

## ADDED Requirements

### Requirement: CSV Import
The system SHALL allow a user to import transactions from a CSV file.

#### Scenario: Generic CSV import
- **WHEN** a user uploads a CSV
- **THEN** the system shows a column-mapping UI matching CSV columns to fields (`occurred_on`, `amount`, `account`, `category`, `note`)
- **AND** displays a preview of the first 20 rows after mapping
- **AND** runs a dry-run validation before commit

#### Scenario: Preset mapping
- **WHEN** a user selects a preset (Finku, Money Lover, Spendee)
- **THEN** the column mapping is pre-filled

#### Scenario: Commit import
- **WHEN** the user confirms a validated mapping
- **THEN** transactions are created in a background job
- **AND** the user is notified upon completion with counts of created, skipped, and failed rows

### Requirement: Duplicate Detection
The system SHALL detect likely duplicates during import.

#### Scenario: Same date and amount
- **WHEN** an imported row has the same `occurred_on`, `account`, and `amount` as an existing transaction
- **THEN** the row is flagged as a likely duplicate
- **AND** the user can choose to skip or import anyway per row or in bulk

### Requirement: Full Export
The system SHALL allow a user to export all their data on demand.

#### Scenario: Export request
- **WHEN** a user requests a full export
- **THEN** a background job assembles a ZIP containing CSVs for accounts, transactions, categories, budgets, goals, recurring transactions, snapshots, plus a `manifest.json`
- **AND** delivers a signed download URL by email within 10 minutes for typical accounts

#### Scenario: Export contents are self-describing
- **WHEN** a user inspects the manifest
- **THEN** the manifest specifies schema versions for each CSV
- **AND** documents how to reconstruct relationships (e.g., transfer pairs by `transfer_group_id`)

### Requirement: Scheduled Export
The system SHALL offer optional monthly automated exports.

#### Scenario: Monthly export enabled
- **WHEN** a user enables monthly export
- **THEN** an export ZIP is generated and emailed on the 1st of each month
- **AND** the export covers all data up to the prior month-end
