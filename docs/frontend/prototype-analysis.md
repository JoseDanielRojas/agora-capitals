# Frontend reference: HTML prototype analysis

- Status: reference (not a spec). Specs in `specs/` stay the source of truth.
- Author: frontend (Alejandro), with Claude Code. Date: 2026-12-08.
- Sources (not committed, they live in the project files):
  - `AGORA Capitals · Dashboard del cliente (prototipo).html`: client dashboard (≈2.2 MB, single file, vanilla JS + Three.js + TradingView embeds, sample client "Andrea Vargas").
  - `index.html`: public landing page (≈0.5 MB, single file).

Neither file is production code. They are the visual and copy reference that `product-brief.md` and AC-005.4 point to ("match the prototype's visual style").

## 1. Design language

### Colors (dashboard, default dark theme "Oscuro")

| Prototype token | Value | Role | Proposed Tailwind token |
| --- | --- | --- | --- |
| `--obsidian` | `#0B0D0E` (landing/aurora variant `#070A1A`) | page background | `--color-bg` |
| `--surface` | `#121517` (aurora `#0F1530`) | cards | `--color-surface` |
| `--surface-2` | `#191D20` (aurora `#151C3A`) | inner rows, inputs | `--color-surface-raised` |
| `--line` / `--line-strong` | `rgba(185,189,193,.13)` / `.26` | borders | `--color-border` / `--color-border-strong` |
| `--ivory` | `#F3F0EB` | main text | `--color-text` |
| `--platinum` | `#B9BDC1` | secondary text | `--color-text-secondary` |
| `--muted` | `#8E9398` | captions, labels | `--color-text-muted` |
| `--cobalt` | `#2A6BFF` | primary accent, buttons, active nav | `--color-primary` |
| `--cobalt-ink` | `#7FA6FF` | links, accent text | `--color-primary-ink` |
| `--cobalt-soft` | `rgba(42,107,255,.13)` | selected backgrounds | `--color-primary-soft` |
| `--ok` | `#43B581` | positive, "Listo", gains | `--color-success` |
| `--warn` | `#E2A940` | "Preparación", demo badges, alerts | `--color-warning` |
| `--risk` | `#E8615C` | negative, losses, risk | `--color-danger` |

Each semantic color also has a `-soft` variant (≈12 % alpha) for chip/alert backgrounds.

The dashboard ships **three themes** (`html[data-theme]`: Oscuro (default), Claro, Morado) plus an "aurora" background (radial gradients in blue / violet / teal, subtle grid and sparkles). The landing page is light with the same cobalt accent and a blue→violet gradient on primary buttons.

PR #1 (`apps/web/src/app/globals.css`) has **placeholder** tokens (gold primary `#c9a227`, teal accent, serif display font). They should be replaced with the values above. Token *names* can mostly stay; we need to add `primary-ink`, `primary-soft`, `text-secondary`, `border-strong`, `success`, `warning` and the `-soft` variants.

### Typography

| Prototype var | Font | Use |
| --- | --- | --- |
| `--display` | **Montserrat** 500–800 | page titles (H1 ≈ 32 px), section titles, nav labels (uppercase, letter-spaced) |
| `--body` | **Poppins** 300–600 | body text |
| `--mono` | **Inter** 400–700 (tabular numbers) | figures, prices, tickers, money |
| — | IBM Plex Mono | loaded but barely used |

Body sizes are small and dense: most text is 11–13.5 px. For the real app we should keep the hierarchy but use ≥ 14 px for body text (accessibility, AC-002.1 axe checks).

The prototype loads fonts from Google Fonts. Our CSP (PR #1, `lib/security/csp.ts`) is strict, so load them with **`next/font/google`** (self-hosted at build time, no third-party request).

### Shape and style

- Cards: `border-radius` 14–16 px, 1 px translucent border, surface background, generous padding (≈24 px).
- Inner rows / inputs: 8–12 px radius. Chips, tabs and badges: pill (`999px`).
- Eyebrow labels: tiny uppercase letter-spaced text in cobalt above each H1 ("INICIO", "MI BASE").
- Status chip in the top bar: "Listo" (green), "Preparación" (amber), "No listo" (red).
- "DEMO" / "DATOS DE EJEMPLO" amber outline badges on any non-real data. Keep this pattern: D-13 says never show sample values as real.
- Help `?` icons with tooltips on every card title (plain-language explanations).
- Legal footer note on financial screens: "Herramienta educativa… no constituye asesoría".

## 2. Dashboard screens (prototype)

Layout: fixed **top bar** (logo, diagnostic status chip, KPIs: Fondo de cobertura, Te queda al mes, Capital invertido, Disponible; theme switcher), collapsible **left sidebar** with icon + label, **bottom "AGORA Copilot"** input bar, TradingView ticker tape on top. On mobile the sidebar becomes a drawer (☰) and the KPIs wrap. Routing is hash-based (`#inicio`, `#capital`…).

| Prototype view | Main content | MVP spec | In MVP? |
| --- | --- | --- | --- |
| Inicio · "La sala de bolsa" | geopolitical alert banner, market bias gauge (alcista/bajista), risk thermometer (sentiment, DXY, gold, VIX), heat map, money flows, next event, world markets, "Tus agentes" | 006 | Yes (with official data + free widgets) |
| Macro · "El entorno económico" | market climate, rates & inflation, dollar & volatility, economic calendar, "10 datos", geopolitics, headlines | 006 | Yes (market climate behind flag, D-13) |
| Mercados · "El mercado de hoy" | heat map, watchlist ("Tu monitor"), news pulse, company profile | 006 | Yes (TradingView widgets) |
| Mi capital · "Dónde está tu dinero" | hub with tabs: capital & fund, connected accounts, where it is (by asset / platform), open positions, platform risk | 007 | Yes, **manual data only** (no account connections) |
| Portafolio · "Construcción de portafolio" | current vs plan allocation, rebalancing, diversification, capital allocation, alerts, concentration, max drawdown, stress test | 007 | Yes |
| Mi base · "Tu base financiera" | tu mes (income/expenses bar), emergency fund and how it is computed, debts, goals by stage, protection, treasury movements, how to withdraw from platforms | partly 005/007 | Not listed in brief; see §5 |
| Departamentos · "Tus agentes" | 3D isometric office (Three.js) with 5 departments (Macro, Investment Research, Portfolio, Trading, Risk) + Diagnóstico y Formación + Núcleo; sidebar sub-list of agents | 008 | Yes (only education agent active) |
| Agente educativo · "Tu biblioteca y tu tutor" | ask box + lesson library | 009 | Yes |
| Mi perfil | personal data, access, email notices, privacy | 003 / 012 | Partly (account + privacy) |
| Comunidad ↗ | external link | 005 | Yes (Bell & Desk link) |
| Pregúntale a AGORA, AGORA Copilot bar | rule-based assistant across the app (refuses buy/sell advice) | — | **No** (only the education agent is in scope) |
| Investigar, Operar, Herramientas de trading (calculator, journal, TradingView indicators), Geopolítica (GeoMercados), Plataformas | research and trading tools | — | **No** (brief §Out: trading tools; other agents) |

**Not in the prototype but required by specs** (we design them in the same style):

- **Mi diagnóstico** (AC-005.1): the landing screen of `/dashboard`. Reuse the top-bar status chip and the "Fondo de cobertura" / "Te queda al mes" figures.
- **Locked state** (AC-005.2): nav visible with lock icons + "Activar acceso" card.
- **`/diagnostico`** questionnaire and result screen (spec 002, mobile-first, 360 px).
- **Auth screens**: invite sign-up, login, password recovery, email verification (spec 003). The landing modal ("Iniciar sesión / Crear cuenta") gives the visual reference.
- **`/admin`** (spec 010): no prototype; use the same tokens in a denser table layout.

## 3. Landing page (`index.html`)

Single long page, light theme, top nav with anchors and an "Ingresar" button:

1. **Hero** "Aprendé a decidir vos qué hacer con tu dinero" over an animated candlestick chart, "Mercados en vivo (ejemplo)" card, CTAs "Crear mi cuenta" / "Ver las herramientas".
2. **Visión** "Las reglas del dinero cambiaron".
3. **Sala** "Un piso de trading que trabaja para vos".
4. **Explorador** "Todas las herramientas, en un solo panel": interactive tabs previewing tools.
5. **Herramientas** one by one (market bias, money flows, signals, portfolio templates Conservador / Equilibrado / Crecimiento, company profile, geopolitics, position calculator, net worth).
6. **Comunidad**, **Planes**, **Equipo**, CTA band, **Aliados** (data partners, exchanges), footer.
7. **Access modal**: tabs Iniciar sesión / Crear cuenta with name, email, password and plan selector.

**Conflicts with the current brief/specs (need a decision before building):**

- The brief has **no landing page** in scope; `/` is a placeholder in PR #1. Is the landing part of the MVP?
- **Planes** shows 4 tiers (Explorador gratis, Inversor US$ 49, Mentoría US$ 97, Asesoría 1 a 1). The brief says **one product** and price is open (D-02).
- **"Crear mi cuenta"** with open sign-up and plan choice contradicts the funnel (diagnostic → call → invite link) and D-15 (proposed invite-only). In the MVP the landing CTA should go to `/diagnostico`.
- **"Cuentas conectadas" (OKX, Bitget, BingX, WeTrade, read-only)** contradicts "Mi capital is manual, no connections".
- Most landing tools (signals, calculator, Operar) are out of MVP scope.

## 4. Reusable components to build (shadcn/ui + Tailwind)

| Component | Seen in | Notes |
| --- | --- | --- |
| `AppShell` (top bar + sidebar + mobile drawer) | every dashboard view | sidebar collapsible ("Contraer"), locked items for `pending_payment` |
| `StatusChip` | top bar, Mi diagnóstico | No listo / Preparación / Listo |
| `KpiStat` | top bar, cards | label (uppercase muted) + value (Inter tabular) + optional progress bar |
| `PageHeader` | every view | eyebrow + H1 + subtitle + "Datos de ejemplo" badge |
| `Card` with title, `?` help tooltip, optional `DEMO` badge | everywhere | |
| `SectionTabs` (pill tabs / anchor chips) | Mi base, Mi capital | |
| `Gauge` (semicircle) | Inicio | market bias |
| `StackedBar` + legend | Tu mes, allocations | Recharts or plain CSS |
| `Donut` / allocation vs target bars | Mi capital, Portafolio | Recharts (stack.md) |
| `MoneyRow` / data table | positions, debts, movements | money formatted from minor units, es-CR locale |
| `AlertBanner` (info / warn / risk) | Inicio, Mi base, Portafolio | |
| `TradingViewWidget` | Inicio, Macro, Mercados | lazy client component; PR #1 CSP already allows TradingView frames; the embed script host (`s3.tradingview.com`) must also be allowed (spec 006) |
| `Office3D` + `AgentList` fallback | Departamentos | dynamic import of R3F (AC-008.1/2) |
| `LegalNote` | financial screens | "no constituye asesoría de inversión" |

## 5. Open questions for Alejandro / José

1. Is the **landing page** in MVP scope? If yes, which sections, and do we remove Planes / open sign-up for now?
2. **Mi base** (tu mes, fondo, deudas, metas, protección, tesorería) is a large part of the prototype but not in the brief's nav (AC-005.3). Drop, merge into Mi diagnóstico / Mi capital, or add a spec?
3. **Themes**: spec 001 (AC-001.8) asks for the dark theme only; the prototype has Oscuro / Claro / Morado. Keep dark only for MVP?
4. **Identity manual**: are the prototype colors and fonts the official ones? If so we use them to close the open question in spec 001 and replace the placeholder tokens.
5. **Copilot bar** ("Pregúntale a AGORA"): out of scope, or replace it with a shortcut to the education agent?
6. Prototype calculations (fund months, allocation drift, stress test) are the reference for AC-007.5. We need the sample data set extracted into a fixture (owner of 007).

## 6. Suggested frontend order (on branch `test`)

1. Replace theme tokens and fonts (spec 001, AC-001.8) and build base components (§4) with fake data.
2. `AppShell` + Mi diagnóstico + locked state (spec 005) against fake data until 003/004 land.
3. `/diagnostico` UI (spec 002) once Alejandro's question file is in the repo.
4. 006 → 007 → 009 → 008 screens, each following its `tasks.md`.

Every step still needs its task ID in `tasks.md` and a commit like `feat(dashboard): app shell [T-005.01]`.
