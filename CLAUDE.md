# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**Uangsehat** is a greenfield Rails 8 personal finance web app targeting Indonesian users. It aims for feature parity with finku.id and lays the groundwork for a Phase 2 AI financial planner. Planning documents live in `openspec/`; the Rails app does not exist yet — task 1.1 is `rails new`.

## Environment setup

Ruby is managed by **mise** (`mise.toml` pins Ruby 3.4.8). PostgreSQL 16 is installed via Homebrew. Both must be on PATH in every shell session — add to your shell profile if not already there:

```bash
eval "$(mise activate bash)"   # or zsh
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"
```

## Local object storage (MinIO)

Active Storage uses MinIO locally when `MINIO_ENDPOINT` is set. Start it with Docker:

```bash
docker run -p 9000:9000 -p 9001:9001 \
  -e MINIO_ROOT_USER=minioadmin \
  -e MINIO_ROOT_PASSWORD=minioadmin \
  quay.io/minio/minio server /data --console-address ":9001"
```

Then create the bucket at `http://localhost:9001` (login: minioadmin/minioadmin) and set `MINIO_ENDPOINT=http://localhost:9000` in your shell. Without this env var the app falls back to local disk storage.

## Commands

```bash
# Bootstrap (run once)
bundle install
rails db:create db:migrate db:seed

# Development
bin/dev                        # starts Rails + Tailwind watcher via Foreman

# Tests
bundle exec rspec              # full suite
bundle exec rspec spec/models/user_spec.rb          # single file
bundle exec rspec spec/models/user_spec.rb:42       # single example
bundle exec rspec --tag focus  # focused examples

# Lint / static analysis
bundle exec rubocop            # style
bundle exec rubocop -a         # auto-correct safe offenses
bundle exec brakeman           # security scan
bundle exec bundler-audit check --update  # dependency CVE check

# Background jobs (Solid Queue)
bin/jobs                       # or: bundle exec rake solid_queue:start
```

## Architecture

### Stack decisions
- **Rails 8** with Solid Queue / Cache / Cable — no Redis dependency in MVP
- **Hotwire** (Turbo + Stimulus) + import maps + Tailwind CSS + ViewComponent — no separate JS build step
- **PostgreSQL 16+** with `pgvector` — single store for relational, full-text (`pg_trgm`), and vector workloads
- **money-rails** — all amounts stored as `bigint` minor units (sen) with a paired `currency text` column; never floats
- **Pundit** — every controller action scoped by `current_user`; no cross-user data in MVP
- **Pagy** — v43 dropped `Pagy::Frontend`/`Pagy::Backend` modules; use object API, pass `limit:` per call
- **Active Storage** → Cloudflare R2 in production, MinIO locally
- **Kamal 2** for deployment to a single VPS

### Data model
Every record is owned by `User`. The core graph:

```
User ──┬── FinancialAccount (bank/e_wallet/credit_card/cash/debt)
       ├── Category (parent/child hierarchy, kind: income/expense/transfer)
       ├── Transaction ──── TransferGroup
       ├── Budget ── BudgetPeriod
       ├── SavingsGoal ── Contribution
       ├── RecurringTransaction
       ├── NetWorthSnapshot
       ├── Notification
       └── Ledger::Event (append-only, immutable)
```

### Transfer semantics (critical correctness invariant)
A transfer between two user accounts is **always two `Transaction` rows** with opposite signs on different `FinancialAccount` records, linked by a single `TransferGroup`. This is the most common correctness failure in competitor products. Rules:
- Amounts must be equal (absolute value)
- Both rows must share the same `transfer_group_id` and mutate atomically
- Transfers are excluded from all income/expense aggregates
- UI shows one logical row, expandable to both legs

### Computed values
Account balance, budget spent amount, and net worth are **never stored on the parent record**. They are computed from `transactions` at read time, then cached in period-level snapshot models (`BudgetPeriod`, `NetWorthSnapshot`) for dashboard performance. Indexes: `(account_id, occurred_on)` and `(category_id, occurred_on)`.

### Service objects as tools
All domain mutations are wrapped in plain Ruby service objects (`Transactions::Create`, `Budgets::Update`, etc.) so they can be called as AI agent tools in Phase 2 without HTTP round-trips.

### AI extension points (Phase 1 infrastructure)
- `Ledger::Event` — append-only table; PostgreSQL trigger prevents UPDATE/DELETE
- `embeddings` table — `pgvector(1536)` keyed by polymorphic owner with `model_version`
- `AI::Provider` adapter interface with `Null` (dev/test) and `OpenAI` implementations
- `metadata` JSONB column on `Transaction`, `Budget`, `SavingsGoal`

### Authorization
Pundit policies enforce row-level scoping. No admin CRUD on user data in MVP — production debugging via read-only Rails console with audit logs.

### Sensitive columns (encrypted at rest)
`Transaction#note`, `SavingsGoal#name`, `FinancialAccount#name` — use Rails 7+ `encrypts`.

### Testing strategy
- **Unit** — models, service objects, Pundit policies; 90% line coverage target on `app/models`, `app/services`, `app/policies`
- **Request** — every controller action: happy path + one auth-failure path
- **System** — critical flows (onboarding, add transaction, create budget, hit goal) via Capybara + Cuprite (headless Chrome)
- **Job** — recurring transaction materialization, snapshot job, budget alert job — always test with frozen time

## OpenSpec workflow

Before implementing any task from `openspec/tasks.md`:

1. Identify the capability the task belongs to (e.g. task 2.3 → `user-accounts`)
2. Read `openspec/specs/<capability>/spec.md` for that capability
3. Map every `WHEN/THEN` scenario under `## ADDED Requirements` to one or more RSpec examples — scenario text becomes the example description
4. The task is done when all mapped scenarios pass; `tasks.md` descriptions are summaries, not acceptance criteria

Spec sections use `## ADDED Requirements`, `## CHANGED Requirements`, or `## REMOVED Requirements`. Only implement `ADDED` and `CHANGED`; skip any scenario under `REMOVED`.

Task numbering is `<phase>.<task>` (e.g. 2.3 = Phase 2, task 3). Implementation tasks are in `openspec/tasks.md`; specs are in `openspec/specs/<capability>/spec.md`.

## Out of scope (Phase 2+)
Bank API aggregation (Brick.id, Ayoconnect), receipt OCR, AI chat assistant, investment portfolio tracking, multi-currency UX, native mobile apps (the web app is PWA-installable), shared/family accounts.
