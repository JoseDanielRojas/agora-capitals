# 007 · Mi capital and Portafolio — Design

## `packages/finance`
Pure functions with fixtures extracted from the prototype:
```
summarizeCapital(accounts, positions) -> { byBucket, byPlatform, byAccountType, byAsset, total }
currentAllocation(positions, accounts) -> Record<AssetClass, { amountMinor, pct }>
rebalance(current, targets, toleranceBands?) -> Record<AssetClass, { driftPp, driftMinor, moveMinor }>
diversification(positions) -> { classesCount, topHoldingPct, hhi, ... }   // match prototype metrics
protection(current, plan) -> { maxDrawdownPct, estimatedLossMinor, withinLimit }
stressTest(current, scenarios) -> [{ scenarioId, lossMinor, lossPct }]
```
Step 1 of implementation is to **read the prototype JS** and document each formula in this file before coding (T-007.01).

## Data (migration `capital_portfolio`)
- `capital_accounts(id, user_id, bucket, platform, account_type, amount_minor, currency, as_of, updated_by)`
- `positions(id, user_id, account_id, asset, asset_class, invested_minor, market_value_minor, currency, as_of, updated_by)`
- `allocation_plans(user_id pk, targets jsonb, max_drawdown_pct numeric, agreed_at, updated_by)`
- `asset_class` enum aligned with prototype classes.
- RLS: owner select when `is_active_client()`; admin all (aal2); client write policies only if D-12 = client entry. Admin writes audited via trigger → `admin_audit_log`.
- Multi-currency: store original currency; display converted using an admin-entered FX rate (`official_data` series `usd_crc`) — confirm with Alejandro.

## UI
Recharts donut/bars matching prototype; hover tooltips; tap-to-expand on mobile. Plain-language disclaimer: "Esto no es una recomendación de compra o venta."

## Test plan
| AC | Test |
| --- | --- |
| 007.5 | Unit: prototype fixture → expected outputs (golden tests) |
| 007.1–007.4 | Playwright with seeded client |
| 007.9 | pgTAP cross-tenant |
