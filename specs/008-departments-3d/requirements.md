# 008 · Departamentos (3D office) — Requirements

- Status: Draft
- Owner: B
- Brief reference: §4.3 (5), §6 (Three.js)
- Related decisions: D-14 (inactive agents: "Próximamente" vs link)

## Context
The prototype's 3D floor with 5 departments, the diagnostic & training zone and the core. All agents are visible; at launch only the education agent works. Others show "Próximamente" or link to their page (Mi capital, Portafolio, Macro, Mercados) without AI.

## Acceptance criteria
- **AC-008.1** The 3D office shall load on a typical laptop and a mid-range phone, with the Three.js bundle loaded only when Departamentos is opened.
- **AC-008.2** IF WebGL is unavailable or the scene fails to initialize, THEN the system shall show the agent list fallback with the same actions.
- **AC-008.3** Tapping the education agent shall open `/dashboard/agente`.
- **AC-008.4** Tapping any other agent shall either show "Próximamente" or navigate to its mapped page per config, and shall never error.
- **AC-008.5** The scene shall be keyboard accessible via the list (each agent focusable) and respect `prefers-reduced-motion`.
