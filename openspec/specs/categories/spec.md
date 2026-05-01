# categories Specification

## ADDED Requirements

### Requirement: Category Kinds
The system SHALL support three category kinds: `income`, `expense`, `transfer`.

#### Scenario: Category constrains transaction
- **WHEN** a user records an expense
- **THEN** the category picker only shows categories with kind `expense`

### Requirement: Hierarchy
The system SHALL support a single level of parent → child nesting.

#### Scenario: Create child category
- **WHEN** a user creates a category and selects a parent
- **THEN** the new category is persisted with `parent_id` set
- **AND** appears nested under the parent in the category tree UI

#### Scenario: Disallow grandchildren
- **WHEN** a user attempts to set a parent on a category that already has children, or to create a child of a child
- **THEN** the system returns a validation error

### Requirement: Default Categories
The system SHALL seed an Indonesian default category tree on user onboarding.

#### Scenario: Onboarding seed
- **WHEN** a new user completes onboarding
- **THEN** a category tree is created including: Makanan & Minuman, Transportasi, Belanja, Tagihan & Utilitas, Hiburan, Kesehatan, Pendidikan, Gaji, Bonus, Investasi
- **AND** each category is owned by the user (not shared system records)

### Requirement: Soft Delete
The system SHALL archive categories without orphaning historical transactions.

#### Scenario: Archive category in use
- **WHEN** a user archives a category that has transactions
- **THEN** the category is hidden from new-transaction pickers
- **AND** historical transactions still display the category name
- **AND** the category cannot be selected for new transactions

### Requirement: Bulk Recategorize via Merge
The system SHALL allow merging one category into another.

#### Scenario: Merge categories
- **WHEN** a user merges category A into category B
- **THEN** all transactions previously categorized as A are updated to B in a single database transaction
- **AND** category A is archived
- **AND** an event is appended to the ledger event log for each updated transaction
