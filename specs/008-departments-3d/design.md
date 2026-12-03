# 008 · Departamentos — Design

- `departamentos/page.tsx` (server) renders `<AgentList>` immediately and `<OfficeScene>` via `next/dynamic(() => import('./OfficeScene'), { ssr:false, loading: AgentList })`.
- `OfficeScene` uses `@react-three/fiber` + `drei`; geometry ported from the prototype (or GLB export compressed with Draco/meshopt). Budget: ≤ 1.5 MB transferred for the 3D chunk + assets.
- WebGL detection before mounting; error boundary falls back to list.
- `lib/agents.ts` config: `{ id, name, department, status: 'live'|'soon'|'link', href? }` — single source used by both scene and list (D-14 per agent).
- Pause rendering when tab hidden; cap DPR at 2; reduced motion disables camera animations.

## Test plan
| AC | Test |
| --- | --- |
| 008.1 | Manual on real devices + bundle analyzer check that three is not in other routes |
| 008.2 | Playwright with WebGL disabled flag → list visible |
| 008.3–008.4 | Playwright via list (deterministic) for each agent |
| 008.5 | axe on list; reduced-motion manual |
