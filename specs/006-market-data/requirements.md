# 006 · Inicio, Macro, Mercados — Requirements

- Status: Draft
- Owner: B
- Brief reference: §4.3 (2), §6
- Related decisions: D-13 (market climate), D-16 (VIX symbol), D-17 (TradingView ToS)

## Context
Market screens as in the prototype, using free TradingView widgets (brand visible) and official data Alejandro updates from the admin panel. Nothing sample is shown as real.

## Acceptance criteria
- **AC-006.1** **Inicio** shall show the VIX prominently at the top, crypto Fear & Greed (alternative.me, with attribution next to the value), heatmaps (S&P 500, Nasdaq 100, crypto), mini-charts and the official-data strip.
- **AC-006.2** **Macro** shall show rates, inflation and bonds (official data with date and source), dollar and VIX widgets, economic calendar, geopolitics topics and "Lo que miro yo".
- **AC-006.3** **Mercados** shall show the heatmap with period rotation, a monitor, news and a company profile widget.
- **AC-006.4** All TradingView widgets shall display TradingView branding, and any element without a real source shall be labelled or hidden (market climate hidden unless D-13 provides a source).
- **AC-006.5** Official data values shall show their `as_of` date and source link; IF a value is older than a configured staleness threshold (default 14 days), THEN it shall show a "desactualizado" badge.
- **AC-006.6** Widgets shall load client-side only on these pages and not block page render; IF a widget fails, THEN the rest of the page shall still render.
- **AC-006.7** Only active clients shall access these pages (RLS on `official_data`, `geopolitics_topics`).

## Out of scope
Paid market data, own quotes.
