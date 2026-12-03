# 006 · Market data — Design

## Components
`components/market/TradingViewWidget.tsx` — generic client component: injects the official embed script for a given widget type + config JSON into a container, `next/dynamic({ ssr:false })`, intersection-observer lazy load, error boundary. Widget configs centralized in `lib/market/widgets.ts` (symbols, locale `es`, dark theme). VIX symbol from config (`NEXT_PUBLIC_VIX_SYMBOL`) after D-16 test.

`FearGreed` — server fetch `https://api.alternative.me/fng/` with `revalidate: 3600`; render value + "Fuente: alternative.me".

`OfficialDataStrip` — reads `official_data` latest per series.

## Data (migration `market_data`)
- `official_data(id, series text, label text, value numeric, unit text, as_of date, source_url text, created_by, created_at)`; index (series, as_of desc). RLS: select `is_active_client() or is_admin()`; write admin.
- `geopolitics_topics(id, title, body_md, as_of, source_url, published bool, created_at)`; same RLS (published only for clients).
- `editorial_notes` for "Lo que miro yo" (`body_md`, `as_of`, published).

## CSP
Allow `s3.tradingview.com`, `*.tradingview.com` (frame/script), `api.alternative.me` (server only, no CSP needed).

## Test plan
| AC | Test |
| --- | --- |
| 006.1–006.3 | Playwright: sections present; widget containers mount (network mocked in CI) |
| 006.4 | Manual check against prototype + ToS review notes |
| 006.5 | Unit: staleness badge logic |
| 006.6 | Playwright with widget script blocked → page still renders |
| 006.7 | pgTAP |
