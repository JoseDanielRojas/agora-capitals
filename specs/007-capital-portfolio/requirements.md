# 007 · Mi capital and Portafolio — Requirements

- Status: Draft
- Owner: A
- Brief reference: §4.3 (3, 4), §4.4, §5
- Related decisions: **D-12** (who enters data and update frequency — blocking for final screens)

## Context
**Mi capital** shows where the client's money is: emergency fund, investable cash, and each platform, with breakdown by account type and asset on hover, and positions below. Data is entered manually (no connections). **Portafolio** compares current allocation to the client's plan: rebalancing drift and amounts to move back (never what to buy/sell), diversification, capital protection and a stress test. Calculations must match the prototype for the same data.

## Acceptance criteria
- **AC-007.1** Mi capital shall show totals by bucket (emergency fund, investable cash, each platform) and, on hover/tap, the breakdown by account type and by asset; positions table below (asset, class, invested, value, P/L).
- **AC-007.2** Portafolio shall show current vs target allocation per asset class from the client's plan.
- **AC-007.3** Portafolio shall show, per class, drift (pp and amount) and the amount to move to return to target, without naming instruments to buy or sell.
- **AC-007.4** Portafolio shall show diversification, capital protection (vs plan's max drawdown limit) and a stress test using the prototype's scenarios.
- **AC-007.5** Given the prototype's sample client data as input, every computed figure shall equal the prototype's output (to the cent / 0.1 pp).
- **AC-007.6** Data shall be editable by the admin from `/admin` (always) and, IF D-12 chooses client entry, THEN by the client via forms with validation.
- **AC-007.7** Each value shall show its `as_of` date; empty states shall explain that data is pending.
- **AC-007.8** The system shall never store usernames or passwords of the client's platforms.
- **AC-007.9** A client shall only read their own capital, positions and plan (RLS + pgTAP).

## Out of scope
Bank/broker/exchange connections. Live price updates.
