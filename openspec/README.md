# OpenSpec Proposal: Personal Finance MVP

This directory contains the OpenSpec proposal for the initial MVP of an all-in-one personal finance management web application built on Ruby on Rails 8. It is intended to deliver feature parity with [finku.id](https://finku.id) and lay the groundwork for an AI financial planner in Phase 2.

## How to read this proposal

1. **Start with [`proposal.md`](proposal.md)** — the why, what, and impact at a glance, plus a side-by-side comparison with finku.id.
2. **Skim [`design.md`](design.md)** — technical stack, key data-model decisions (especially transfer semantics and the AI extension points).
3. **Review [`tasks.md`](tasks.md)** — implementation work broken down by capability across roughly 12–14 weeks.
4. **Dive into [`specs/`](specs/)** — one folder per capability, each with formal `WHEN/THEN` scenarios that double as acceptance criteria.

## Capabilities in this change

| # | Capability | Spec |
|---|------------|------|
| 1 | user-accounts | [`specs/user-accounts/spec.md`](specs/user-accounts/spec.md) |
| 2 | financial-accounts | [`specs/financial-accounts/spec.md`](specs/financial-accounts/spec.md) |
| 3 | transactions | [`specs/transactions/spec.md`](specs/transactions/spec.md) |
| 4 | categories | [`specs/categories/spec.md`](specs/categories/spec.md) |
| 5 | budgeting | [`specs/budgeting/spec.md`](specs/budgeting/spec.md) |
| 6 | savings-goals | [`specs/savings-goals/spec.md`](specs/savings-goals/spec.md) |
| 7 | recurring-transactions | [`specs/recurring-transactions/spec.md`](specs/recurring-transactions/spec.md) |
| 8 | reports-analytics | [`specs/reports-analytics/spec.md`](specs/reports-analytics/spec.md) |
| 9 | net-worth | [`specs/net-worth/spec.md`](specs/net-worth/spec.md) |
| 10 | notifications | [`specs/notifications/spec.md`](specs/notifications/spec.md) |
| 11 | data-portability | [`specs/data-portability/spec.md`](specs/data-portability/spec.md) |
| 12 | ai-foundation | [`specs/ai-foundation/spec.md`](specs/ai-foundation/spec.md) |

## Out of scope (Phase 2+)

- Bank API aggregation (Brick.id, Ayoconnect)
- Receipt OCR
- AI chat assistant ("FinGPT" equivalent)
- Investment portfolio tracking
- Multi-currency UX (schema is multi-currency-ready)
- Native mobile apps (the web app is PWA-installable)
- Shared / family / household accounts
