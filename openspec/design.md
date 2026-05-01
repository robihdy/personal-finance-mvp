# Technical Design

## Stack

- **Framework.** Ruby on Rails 8, Ruby 3.3+
- **Frontend.** Hotwire (Turbo + Stimulus), import maps, Tailwind CSS, ViewComponent
- **Database.** PostgreSQL 16+ with `pgvector` extension
- **Background jobs.** Solid Queue (in PostgreSQL), Solid Cache, Solid Cable
- **Object storage.** S3-compatible (Cloudflare R2 in production, MinIO locally)
- **Email.** Action Mailer with Postmark or AWS SES
- **Search.** PostgreSQL trigram indexes (`pg_trgm`) — no Elasticsearch in MVP
- **Deployment.** Kamal 2 to a single VPS for MVP; horizontal scale path is well-understood
- **CI.** GitHub Actions: lint (RuboCop), test (RSpec), security (Brakeman, bundler-audit), deploy

## Why these choices

- **Rails 8.** Solid Queue / Cache / Cable remove Redis as a hard dependency for the MVP, simplifying operations. Hotwire delivers SPA-like responsiveness without a separate frontend stack — critical for a small team.
- **PostgreSQL with `pgvector`.** Single data store for transactional, full-text, and vector workloads. Avoids a vector DB sidecar (Pinecone, Qdrant) until scale demands it.
- **`money-rails`.** Currency-safe arithmetic. Stores amounts as integer minor units (sen) to avoid floating-point error.

## Data model overview

Every record is owned by a `User`. Pundit policies enforce row-level scoping; there is no cross-user data sharing in MVP.

The transactional core uses a single `transactions` table with a `kind` enum (`income`, `expense`, `transfer`). Transfers between user-owned accounts are represented as **two** transactions in a `TransferGroup` — one negative on the source account, one positive on the destination — so reports never double-count and net cash flow stays correct.

Computed values (account balance, budget spent, net worth) are **not** stored on the parent record. They are computed on-read from the transactions table with appropriate indexes (`account_id, occurred_on`, `category_id, occurred_on`) and cached at the period level (`BudgetPeriod`, `NetWorthSnapshot`) for fast dashboards.

```
User ──┬── FinancialAccount ──┐
       │                       │
       ├── Category ────────── │
       │           │           │
       │           ▼           │
       │      Transaction ◀────┤
       │           │           │
       │           ▼           │
       │     TransferGroup ────┘
       │
       ├── Budget ── BudgetPeriod
       │
       ├── SavingsGoal ── Contribution
       │
       ├── RecurringTransaction
       │
       ├── NetWorthSnapshot
       │
       ├── Notification
       │
       └── Ledger::Event (append-only)
```

## Transfer semantics (the Finku gap)

A transfer between user-owned accounts must:

1. Create exactly two `Transaction` rows with opposite signs on different `FinancialAccount` records.
2. Be linked by a single `transfer_group_id` so they are mutated atomically.
3. Be excluded from income and expense aggregates in all reports.
4. Be displayed as a single logical row in transaction lists, expandable to show both legs.

This is the most common correctness failure in competitor products (including current finku.id). Building it correctly from the start avoids painful migrations later.

## Money

All amounts are stored as integer minor units in a `bigint` column with a paired `currency` `text` column, via the `monetize` macro from `money-rails`. The MVP supports IDR only; the schema is multi-currency-ready for Phase 2 (per-account currency, FX gain/loss).

## AI extension points

The MVP is not an AI product, but it is built so that a Phase 2 AI agent can act on user data without a rewrite:

- **Event log.** `Ledger::Event` appends a row for every mutation (transaction created, budget breached, goal hit). The agent reads this stream to build context. PostgreSQL triggers prevent UPDATE/DELETE.
- **Embeddings.** `embeddings` table holds vector representations of transaction notes, category descriptions, and goal narratives, keyed by polymorphic owner. Index uses `ivfflat` for early scale, `hnsw` once volume justifies the build cost.
- **Adapter interface.** All LLM calls go through `AI::Provider`, an abstract adapter with `generate`, `embed`, and `stream`. MVP ships with `Null` (no-op, used in test/dev) and `OpenAI` implementations; the production provider is configurable.
- **Tool surface.** Internal services (`Transactions::Create`, `Budgets::Update`, etc.) are designed as plain Ruby objects with structured inputs so a future agent can call them as tools without HTTP round-trips.

## Authorization

Pundit, every controller scoped by `current_user`. There are no admin-facing CRUD operations on user data in the MVP — operational debugging uses read-only Rails console with audit logs.

## Testing strategy

- **Unit.** Models, service objects, policies. Target 90% line coverage on `app/models`, `app/services`, `app/policies`.
- **Request.** Every controller action with happy path and one auth-failure path.
- **System.** Critical user flows (onboarding, add transaction, create budget, hit goal) via Capybara + Cuprite (headless Chrome).
- **Job.** Recurring transaction materialization, snapshot job, budget alert job — tested with frozen time.

## Privacy and security

- All amounts and notes are encrypted at rest using Rails 7+ `encrypts` for high-sensitivity columns (`Transaction#note`, `SavingsGoal#name`, `FinancialAccount#name`).
- TLS-only; HSTS preload after launch.
- Rack::Attack rate-limits login, password reset, and registration.
- No third-party analytics in MVP except self-hosted PostHog for product metrics; no Google Analytics, no Facebook Pixel.
- Full data export available on demand and on account deletion.

## Decisions revisited in Phase 2

- **Bank API aggregation.** Brick.id and Ayoconnect both viable; pricing and coverage need re-evaluation closer to Phase 2.
- **Multi-currency UX.** Schema is ready; the UX (per-account currency display, FX gain/loss accounting) is the actual work.
- **Shared accounts.** Add a `Household` parent model; transactions and accounts gain optional `household_id`. Pundit policies extend to household membership.
- **AI chat assistant.** Builds on `Ledger::Event`, embeddings, and `AI::Provider`. Will start with transaction auto-categorization and natural-language transaction entry before conversational planning.
