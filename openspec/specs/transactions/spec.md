# transactions Specification

## ADDED Requirements

### Requirement: Transaction Kinds
The system SHALL support three transaction kinds: `income`, `expense`, `transfer`.

#### Scenario: Record expense
- **WHEN** a user records an expense with amount, account, category, `occurred_on`, and optional note
- **THEN** a `Transaction` row is created with `kind = expense`
- **AND** the account balance is recomputed on next read

#### Scenario: Record income
- **WHEN** a user records income
- **THEN** a `Transaction` row is created with `kind = income`
- **AND** the category must be one whose `kind` is `income`

### Requirement: Transfer Integrity
The system SHALL record a transfer as exactly two linked transactions with opposite signs on different accounts.

#### Scenario: Valid transfer
- **WHEN** a user submits a transfer of IDR 200,000 from account A to account B
- **THEN** a `TransferGroup` is created
- **AND** two `Transaction` rows are created: one with kind `transfer` and amount −200,000 on A, one with kind `transfer` and amount +200,000 on B
- **AND** both rows reference the same `transfer_group_id`

#### Scenario: Same-account transfer rejected
- **WHEN** a user submits a transfer with source equal to destination
- **THEN** the system returns a validation error
- **AND** no transactions are created

#### Scenario: Transfer excluded from income/expense
- **WHEN** any income or expense report is computed for a date range containing transfer transactions
- **THEN** transfer transactions are not counted in income or expense totals

### Requirement: Atomic Transfer Mutation
The system SHALL mutate both legs of a transfer together.

#### Scenario: Edit transfer amount
- **WHEN** a user changes the amount of a transfer
- **THEN** both leg amounts are updated within a single database transaction
- **AND** the change is rolled back if either update fails

#### Scenario: Delete transfer
- **WHEN** a user deletes a transfer
- **THEN** both legs are deleted in the same database transaction

### Requirement: Receipt Attachments
The system SHALL allow users to attach an image or PDF receipt to any transaction.

#### Scenario: Attach receipt
- **WHEN** a user uploads a JPEG, PNG, or PDF up to 10 MB to a transaction
- **THEN** the file is stored via Active Storage and linked to the transaction
- **AND** an image preview is shown on the transaction detail page

#### Scenario: Reject oversize attachment
- **WHEN** a user uploads a file larger than 10 MB
- **THEN** the upload is rejected with a validation error before any storage write

### Requirement: Tags
The system SHALL allow users to attach free-form tags to transactions in addition to a single category.

#### Scenario: Filter by tag
- **WHEN** a user filters the transaction list by a tag
- **THEN** only transactions carrying that tag are returned

### Requirement: Bulk Operations
The system SHALL allow users to bulk recategorize, retag, or delete transactions.

#### Scenario: Bulk recategorize
- **WHEN** a user selects N transactions and chooses a new category
- **THEN** all N transactions are updated within one database transaction
- **AND** an event is appended to the ledger event log per transaction

### Requirement: Search and Filter
The system SHALL support filtering by date range, account, category, kind, tag, and free-text note search.

#### Scenario: Combined filters
- **WHEN** a user filters by account A, category C, and a date range
- **THEN** only transactions matching all three constraints are returned
- **AND** results are paginated using cursor-based pagination

#### Scenario: Free-text search
- **WHEN** a user enters a search term
- **THEN** the system uses a `pg_trgm` index on `Transaction#note` to return matches
- **AND** combines with any other active filters
