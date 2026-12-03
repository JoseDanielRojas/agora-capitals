# ADR-0001: Single monorepo, modular monolith

- Status: Accepted
- Date: 2026-12-03

## Context
Two developers, one product, one database. The brief describes "one web application with two parts" sharing data. Strict per-client data isolation is required.

## Decision
One repository (`agora-capitals`) with pnpm workspaces + Turborepo: `apps/web` (Next.js, frontend + backend) and framework-free packages for business logic (`packages/diagnostic`, `packages/finance`). Specs and docs live next to the code.

## Consequences
- One PR can change schema, RLS, server and UI atomically; specs and code stay in lockstep.
- No inter-service auth, versioning or deployment coordination.
- If a separate service is ever needed (e.g. a heavy AI worker), packages make extraction straightforward.
