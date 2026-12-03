# 005 · Dashboard shell, Mi diagnóstico, Comunidad — Requirements

- Status: Draft
- Owner: B
- Brief reference: §4.3 (1, 6), §2
- Related decisions: D-08 (Guía de mi sesión), D-11 (Bell & Desk)

## Context
The dashboard layout, navigation, locked state and the first screen a client sees: their own diagnostic. Visual style follows the HTML prototype (dark, AGORA identity).

## User stories
- As a client, the first thing I see is my own diagnostic, saved since I answered it.
- As a pending client, I see what I'm buying before paying.
- As a client, I can open the community from the dashboard.

## Acceptance criteria
- **AC-005.1** WHEN an active client opens `/dashboard`, the system shall land on **Mi diagnóstico** showing result, date, coverage months, monthly surplus and a read-only summary of answers.
- **AC-005.2** WHILE status is `pending_payment`, the shell shall show Mi diagnóstico plus an "Activar acceso" card, and all other nav items shall appear locked (visible, not clickable, with lock icon).
- **AC-005.3** The navigation shall include: Mi diagnóstico, Inicio, Macro, Mercados, Mi capital, Portafolio, Departamentos, Agente educativo, Comunidad.
- **AC-005.4** The layout shall be responsive (bottom nav or drawer on mobile, sidebar on desktop) and match the prototype's visual style.
- **AC-005.5** WHEN the client clicks Comunidad, the system shall open the configured Bell & Desk URL in a new tab.
- **AC-005.6** IF "Guía de mi sesión" is enabled (D-08), THEN Mi diagnóstico shall show the latest guide text written by the admin for that client, read-only.
- **AC-005.7** IF a client has no linked diagnostic, THEN Mi diagnóstico shall show an empty state explaining how to contact AGORA.

## Out of scope
SSO or embedded content from Bell & Desk (later, D-11).
