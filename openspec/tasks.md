# Implementation Tasks

Tasks are grouped by phase. Each task is implementation-sized (1–3 days). Numbering is `<phase>.<task>` for stable references in PRs and issue tracker.

## 1. Foundation (Week 1–2)

- [x] 1.1 Initialize Rails 8 application with PostgreSQL, Tailwind CSS, Hotwire (Turbo + Stimulus), import maps
- [x] 1.2 Configure Solid Queue (background jobs), Solid Cache, Solid Cable
- [x] 1.3 Install `pgvector` PostgreSQL extension and migration
- [x] 1.4 Set up RSpec, FactoryBot, SimpleCov, RuboCop, Brakeman, bundler-audit in CI
- [x] 1.5 Configure Sentry (or Honeybadger) for error reporting and Lograge for structured logs
- [x] 1.6 Set up Active Storage with S3-compatible backend (Cloudflare R2 in production, MinIO locally)
- [x] 1.7 Add `money-rails`, `pundit`, `pagy`, `chartkick`, `groupdate`, `view_component` gems
- [x] 1.8 Define base layout, navigation shell, design tokens (colors, type scale, spacing)
- [ ] 1.9 Set up GitHub Actions for test, lint, security scan, and Kamal 2 deploy

## 2. user-accounts (Week 2–3)

- [ ] 2.1 Generate `User` model with email, encrypted password, timezone, locale (default `id-ID`), `verified_at`
- [ ] 2.2 Implement registration with email + password, server-side strength check (`zxcvbn-rb`)
- [ ] 2.3 Implement email verification token flow with 24-hour expiry
- [ ] 2.4 Implement login with rate limiting (Rack::Attack) and session management
- [ ] 2.5 Implement password reset flow with single-use tokens
- [ ] 2.6 Build profile page (display name, avatar, timezone, locale, currency preference)
- [ ] 2.7 Build onboarding wizard: choose primary currency (IDR default), add first account, pick category template
- [ ] 2.8 Implement account deletion with 30-day grace and full data export

## 3. financial-accounts (Week 3)

- [ ] 3.1 Define `FinancialAccount` model with `kind` enum: `bank`, `e_wallet`, `credit_card`, `cash`, `debt`
- [ ] 3.2 Add per-kind metadata (bank name, last-4 digits, statement day for credit cards, credit limit)
- [ ] 3.3 Implement opening balance and current balance (computed from transactions + opening)
- [ ] 3.4 CRUD UI with account icons by kind and color customization
- [ ] 3.5 Soft-delete (archive) with retention of transaction history
- [ ] 3.6 Implement Pundit policies: user only sees and mutates their own accounts

## 4. categories (Week 3–4)

- [ ] 4.1 Define `Category` model with `kind` (`income`/`expense`/`transfer`), `parent_id` (self-referential), color, icon
- [ ] 4.2 Seed Indonesian default category tree (Makanan & Minuman, Transportasi, Belanja, Tagihan & Utilitas, Hiburan, Kesehatan, Pendidikan, Gaji, Bonus, Investasi)
- [ ] 4.3 CRUD UI with drag-to-reparent and bulk recategorize
- [ ] 4.4 Add `archived_at` for soft-delete that preserves historical attribution
- [ ] 4.5 Add `display_order` and category-merge action

## 5. transactions (Week 4–6)

- [ ] 5.1 Define `Transaction` model with `kind` (`income`/`expense`/`transfer`), amount (`Money`), `occurred_on`, note, `financial_account_id`, `category_id`
- [ ] 5.2 Introduce `TransferGroup` linking two opposite-sign transactions on different accounts
- [ ] 5.3 Validate transfer integrity (amounts equal, accounts differ, both kind `transfer`) at the model level
- [ ] 5.4 Implement transaction creation form with quick-add bar on dashboard
- [ ] 5.5 Implement transaction list with filters (date range, account, category, kind, search) and infinite scroll
- [ ] 5.6 Implement bulk edit (recategorize, retag, delete) inside one DB transaction
- [ ] 5.7 Add receipt attachment via Active Storage with image/PDF preview
- [ ] 5.8 Add free-form tags (`Tag`, `Tagging`) separate from categories
- [ ] 5.9 Background job to recompute and cache account balance after any transaction mutation

## 6. budgeting (Week 6–7)

- [ ] 6.1 Define `Budget` model: `category_id`, period (`weekly`/`monthly`/`yearly`), amount, rollover policy
- [ ] 6.2 Define `BudgetPeriod` materialized snapshots with `start_date`, `end_date`, computed `spent_amount`
- [ ] 6.3 Implement budget creation UI grouped by category
- [ ] 6.4 Compute spent amount from transactions; surface progress bars per category
- [ ] 6.5 Implement rollover (`none`, `surplus_only`, `surplus_and_deficit`) at period boundary
- [ ] 6.6 Trigger notifications at 80% and 100% thresholds (idempotent per period)
- [ ] 6.7 Build budget overview page with totals and per-category drill-down

## 7. savings-goals (Week 7–8)

- [ ] 7.1 Define `SavingsGoal` model: name, `target_amount`, `target_date`, `source_account_id`, status
- [ ] 7.2 Define `Contribution` model linked to a goal and (optionally) a transaction
- [ ] 7.3 Implement goal creation, edit, archive UI with progress visualization
- [ ] 7.4 Implement manual contribution flow (creates a transfer transaction to a notional goal account)
- [ ] 7.5 Implement scheduled auto-contribution (e.g., 25th of each month) via Solid Queue
- [ ] 7.6 Surface "behind / on track / ahead" status based on linear pace to `target_date`

## 8. recurring-transactions (Week 8–9)

- [ ] 8.1 Define `RecurringTransaction` model with cadence (RRULE-style or simple enum), `next_run_on`, `end_on`
- [ ] 8.2 Daily Solid Queue job materializes due recurring transactions into real `Transaction` records
- [ ] 8.3 Implement create/edit UI with cadence picker (daily, weekly, monthly, yearly, custom every-N)
- [ ] 8.4 Implement bill-reminder notifications N days before `next_run_on` (configurable per series, default 3)
- [ ] 8.5 Show upcoming bills on dashboard with quick "mark paid" / "skip next" actions

## 9. reports-analytics (Week 9–10)

- [ ] 9.1 Build dashboard: this-month income, expense, savings rate, top 5 categories, upcoming bills, goal progress
- [ ] 9.2 Build cash-flow report: month-by-month income vs expense bar chart with rolling-average line
- [ ] 9.3 Build category breakdown: pie + drill-down to filtered transaction list
- [ ] 9.4 Build trends report: per-category 12-month line chart with multi-category overlay
- [ ] 9.5 Implement CSV export of any filtered transaction list (streaming for large lists)
- [ ] 9.6 Implement PDF monthly statement export via Prawn — *stretch goal*

## 10. net-worth (Week 10)

- [ ] 10.1 Define `NetWorthSnapshot` model: `captured_on`, `assets_total`, `liabilities_total`
- [ ] 10.2 Daily Solid Queue job creates one snapshot per user per day (idempotent)
- [ ] 10.3 Build net-worth chart on dashboard with toggleable assets/liabilities series
- [ ] 10.4 Allow `ManualAsset` entries for non-tracked assets (e.g., property, vehicle valuation)

## 11. notifications (Week 10–11)

- [ ] 11.1 Define `Notification` model with `kind`, `payload`, `read_at`, `delivered_at`
- [ ] 11.2 Implement email delivery via Action Mailer (Postmark or AWS SES)
- [ ] 11.3 Implement in-app inbox with Turbo Stream live updates
- [ ] 11.4 Build per-user preference page (per-event channel toggles)
- [ ] 11.5 Add daily digest option (collapse multiple notifications into one email at user's chosen hour)

## 12. data-portability (Week 11)

- [ ] 12.1 Implement CSV import: column mapping UI, preview, dry-run, commit
- [ ] 12.2 Provide preset mappings for Finku, Money Lover, Spendee export formats
- [ ] 12.3 Duplicate-detection on import (same `occurred_on`, account, amount)
- [ ] 12.4 Implement full account export (ZIP of CSVs + JSON manifest)
- [ ] 12.5 Implement scheduled monthly export delivered by email (opt-in)

## 13. ai-foundation (Week 11–12)

- [ ] 13.1 Define `Ledger::Event` immutable append-only model logging every financial mutation with actor, kind, payload, `occurred_at`
- [ ] 13.2 Add PostgreSQL trigger preventing UPDATE/DELETE on `ledger_events`
- [ ] 13.3 Add `metadata` JSONB column to `Transaction`, `Budget`, `SavingsGoal` for AI-attached context
- [ ] 13.4 Add `embeddings` table (`pgvector`) keyed by polymorphic owner with `model_version`, `vector(1536)`
- [ ] 13.5 Define `AI::Provider` adapter interface (`generate`, `embed`, `stream`) with `Null` and `OpenAI` implementations
- [ ] 13.6 Wrap every domain mutation in a service object (`Transactions::Create`, `Budgets::Update`, etc.) so the future agent can call them as tools
- [ ] 13.7 Document the extension contract in `docs/ai-foundation.md` with examples for Phase 2 contributors

## 14. Hardening & Launch (Week 12–14)

- [ ] 14.1 Penetration test (StackHawk or external vendor)
- [ ] 14.2 Backup strategy: nightly logical PostgreSQL dump, weekly full, 30-day retention, restore drill
- [ ] 14.3 Privacy policy, ToS, data-handling page reviewed by legal
- [ ] 14.4 Load test happy paths to 100 concurrent users with k6
- [ ] 14.5 Closed beta onboarding (~50 users), feedback collection via PostHog (self-hosted)
- [ ] 14.6 Public launch checklist: domain, TLS, status page, on-call rotation, runbook
