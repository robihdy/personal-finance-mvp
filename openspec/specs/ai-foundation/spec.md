# ai-foundation Specification

This capability ships **no user-facing AI features**. It establishes the data and code surfaces required by Phase 2 AI work (transaction auto-categorization, conversational planner, goal recommendations) so that those features do not require schema migrations or refactors.

## ADDED Requirements

### Requirement: Ledger Event Log
The system SHALL append an immutable `Ledger::Event` record for every financial mutation.

#### Scenario: Transaction created
- **WHEN** a transaction is created through any code path (UI, import, recurring materialization, future agent)
- **THEN** a `Ledger::Event` is appended with `kind = transaction.created`, `actor_id`, `subject_type`, `subject_id`, `payload` (the post-state), and `occurred_at`

#### Scenario: Append-only enforcement
- **WHEN** any code attempts to UPDATE or DELETE a `Ledger::Event` row
- **THEN** the operation is rejected at the database level via PostgreSQL trigger
- **AND** the model class lacks setters for previously-set columns

#### Scenario: Coverage
- **WHEN** any of the following occur — `Transaction` create/update/delete, `Budget` threshold breach, `SavingsGoal` completion, `Contribution` recorded, `RecurringTransaction` materialized
- **THEN** a corresponding `Ledger::Event` is appended in the same database transaction

### Requirement: Embedding Storage
The system SHALL persist vector embeddings for free-text fields used by future AI features.

#### Scenario: Transaction note embedding
- **WHEN** a transaction is created or updated with a non-empty note
- **THEN** a Solid Queue job is enqueued for embedding generation
- **AND** the resulting vector is stored in `embeddings` with `owner` (polymorphic to the transaction), `field = note`, `vector` of dimension 1536, and `model_version`

#### Scenario: Stub provider in test
- **WHEN** the configured AI provider is the `Null` provider (default in test and development)
- **THEN** embedding jobs return a deterministic zero vector
- **AND** no external API calls are made

### Requirement: AI Provider Adapter
The system SHALL define a stable adapter interface (`AI::Provider`) for LLM operations.

#### Scenario: Interface contract
- **WHEN** any code calls `AI::Provider.current.generate(...)`, `embed(...)`, or `stream(...)`
- **THEN** the call is dispatched to the configured implementation (`Null`, `OpenAI`, future)
- **AND** all implementations conform to the same input and output types defined in `AI::Provider`

#### Scenario: Provider switch
- **WHEN** the `AI_PROVIDER` configuration changes
- **THEN** subsequent calls go to the new provider
- **AND** no application code outside the adapter requires modification

### Requirement: Service-Object Tool Surface
The system SHALL expose every domain mutation as a plain Ruby service object that accepts and returns structured data.

#### Scenario: Programmatic transaction creation
- **WHEN** code calls `Transactions::Create.call(user:, attributes:)`
- **THEN** the same validations, side effects, and ledger event emission occur as in the UI path
- **AND** the result is a struct with `success?`, `transaction`, and `errors`

#### Scenario: Stable contract
- **WHEN** a service object's input or output is changed in a backward-incompatible way
- **THEN** the change is recorded in `docs/ai-foundation.md` change log
- **AND** the prior signature is supported for at least one minor release

### Requirement: Metadata Columns for AI Attribution
The system SHALL provide `metadata` JSONB columns on `Transaction`, `Budget`, and `SavingsGoal` for AI-attached context.

#### Scenario: AI-suggested category recorded
- **WHEN** a future agent assigns a category to a transaction
- **THEN** the agent writes its suggestion confidence and prompt version into `Transaction#metadata`
- **AND** the existing `category_id` column remains the source of truth for reports
