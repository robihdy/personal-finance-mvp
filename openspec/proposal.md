# Add Personal Finance MVP

## Why

Indonesians who want to manage their money rigorously have to choose between local mobile-only apps (finku.id, BukuKas) with shallow budgeting, expensive Western apps (YNAB, Monarch) priced for non-Indonesian incomes, or DIY spreadsheets. None offer a privacy-respecting, web-first, AI-extensible foundation that handles multiple Indonesian financial account types (bank, e-wallet, credit card, cash, debt) with proper double-entry transfer semantics and a clean data model ready for AI features.

We are building a web-first MVP on Ruby on Rails 8 that achieves parity with finku.id's core feature set (transactions, budgeting, savings) and adds the foundations — account-type awareness, transfer correctness, hierarchical categorization, period-aware budgets, and AI extension points — that will let us ship a meaningfully better AI financial planner in Phase 2 without rewriting the core.

This proposal describes the **MVP only**. AI assistant chat ("FinGPT" equivalent), bank API integration, receipt OCR, and mobile-native apps are explicitly out of scope and will be tracked as future change proposals.

## Differentiation from finku.id

| Dimension | finku.id today | This MVP |
|-----------|----------------|----------|
| Platform | Mobile only | Web-first, PWA-installable on mobile |
| Account types | Limited typing | `bank`, `e_wallet`, `credit_card`, `cash`, `debt` with type-aware UX |
| Transfers | Often shows as expense + income, distorts reports | Atomic two-leg transfers via `TransferGroup`, never double-counted |
| Categories | Flat | Two-level hierarchy with merge & bulk recategorize |
| Budgets | Simple monthly cap | Period-based (`weekly`, `monthly`, `yearly`) with rollover policies and 80%/100% alerts |
| Savings goals | Basic tracking | Pace classification (`behind`/`on_track`/`ahead`), scheduled auto-contributions |
| Recurring / bills | Manual entry | Cadence templates with reminders, skip, and pause |
| Reports | Limited | Cash-flow, breakdown, trend, net worth, configurable ranges, CSV export |
| Data portability | Limited | CSV import with presets (incl. Finku format), full export, optional scheduled monthly export |
| AI surface | FinGPT chat bolted on | Event log, `pgvector` embeddings table, adapter interface designed in from day 1 |
| Privacy | Mobile-app analytics, third-party SDKs | TLS-only, encrypted sensitive columns, no third-party trackers, full export on demand |

## What Changes

This is the initial change for a new product. There is no prior system.

The MVP introduces twelve new capabilities:

- **user-accounts** — registration, password authentication, email verification, profile, onboarding wizard
- **financial-accounts** — multi-type accounts (bank, e-wallet, credit card, cash, debt) owned by the user
- **transactions** — income, expense, and transfer entries with notes, tags, and receipt attachments
- **categories** — hierarchical (parent/child) categories with system defaults and user customization
- **budgeting** — period-based budgets per category with rollover and breach alerts
- **savings-goals** — target-amount, target-date goals with manual and automated contributions
- **recurring-transactions** — scheduled income/expenses with bill reminders before due dates
- **reports-analytics** — dashboards, cash-flow, category breakdown, trend charts, CSV export
- **net-worth** — daily snapshots of total assets minus liabilities with history charts
- **notifications** — email and in-app delivery for budget breach, bill due, goal milestone events
- **data-portability** — CSV import (Finku, Money Lover, generic schemas) and full data export
- **ai-foundation** — immutable event log, `pgvector` embeddings table, and adapter interfaces required by Phase 2 AI features

## Impact

- **New codebase.** Greenfield Rails 8 application; no existing system affected.
- **Affected users.** Internal team (dogfood) → closed beta (~50 users) → public launch in Indonesia.
- **Data store.** PostgreSQL 16+ with `pgvector` extension; Active Storage on S3-compatible storage.
- **Operational footprint.** Single Rails app with Solid Queue background jobs; no microservices.
- **Timeline target.** 12–14 weeks from kickoff to closed beta (see [`tasks.md`](tasks.md)).
- **Out of scope (deferred to Phase 2+).** Bank API aggregation (Brick, Ayoconnect), receipt OCR, AI chat assistant, investment portfolio tracking, multi-currency UX, native mobile apps (web is PWA-installable), shared/family accounts.

## Key risks

- **Transfer correctness is foundational.** Getting the two-leg `TransferGroup` model right at v1 prevents the most common competitor failure mode. Allocate engineering review accordingly.
- **AI foundation may feel premature.** The cost is small (one events table, one embeddings table, one adapter interface). The cost of *not* doing it is a painful retrofit when Phase 2 starts.
- **Indonesian-localised category seed.** Needs review by a native finance-product PM, not just translation. Allocate one design review pass.
- **Scope discipline.** Bank integration and AI chat are deliberately out of MVP. Pressure to add them mid-build is the largest delivery risk; this proposal is the artifact to point back to.
