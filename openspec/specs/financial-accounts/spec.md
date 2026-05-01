# financial-accounts Specification

## ADDED Requirements

### Requirement: Account Types
The system SHALL support five financial account kinds: `bank`, `e_wallet`, `credit_card`, `cash`, `debt`.

#### Scenario: Create bank account
- **WHEN** a user creates a financial account with kind `bank`, a name, an opening balance, and an opening date
- **THEN** the account is persisted with the user as owner
- **AND** the opening balance is recorded as the starting point for balance computation

#### Scenario: Create credit card
- **WHEN** a user creates an account with kind `credit_card`
- **THEN** the form requires a credit limit and a statement closing day
- **AND** the displayed balance shows current outstanding (negative) and available credit

#### Scenario: Create e-wallet
- **WHEN** a user creates an account with kind `e_wallet`
- **THEN** the form offers a provider selector with Indonesian providers (GoPay, OVO, DANA, ShopeePay, LinkAja)
- **AND** the selection is stored as metadata

### Requirement: Balance Computation
The system SHALL compute current balance as opening balance plus the signed sum of all non-archived transactions on the account.

#### Scenario: Balance after expense
- **WHEN** a user records an expense of IDR 50,000 against an account with balance IDR 500,000
- **THEN** the displayed balance for that account becomes IDR 450,000

#### Scenario: Balance after transfer
- **WHEN** a transfer of IDR 100,000 is recorded from account A to account B
- **THEN** account A's balance decreases by IDR 100,000
- **AND** account B's balance increases by IDR 100,000

### Requirement: Account Archival
The system SHALL allow users to archive an account without losing its transaction history.

#### Scenario: Archive
- **WHEN** a user archives an account
- **THEN** the account no longer appears in default account lists or quick-add pickers
- **AND** historical transactions and reports continue to include it
- **AND** the account can be unarchived

#### Scenario: Archive with non-zero balance warning
- **WHEN** a user archives an account whose computed balance is non-zero
- **THEN** the system shows a confirmation dialog explaining the residual balance
- **AND** proceeds only on explicit confirmation

### Requirement: Authorization
The system SHALL ensure a user can only see and mutate their own financial accounts.

#### Scenario: Cross-user access attempt
- **WHEN** an authenticated user requests `/financial_accounts/:id` belonging to another user
- **THEN** the system returns HTTP 404
