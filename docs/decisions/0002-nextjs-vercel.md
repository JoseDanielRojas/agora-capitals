# ADR-0002: Next.js on Vercel

- Status: Accepted
- Date: 2026-12-03

## Context
Need a responsive, fast-on-mobile web app with server endpoints (webhooks, server-side validation) and low ops burden. The brief suggests Next.js + Vercel.

## Decision
Next.js App Router (TypeScript), deployed on Vercel. Server Components by default; Server Actions for forms; Route Handlers for webhooks. Preview deployment per PR.

## Consequences
- Minimal infra work; reviewers get a live URL per PR.
- Some Vercel coupling (env, cron); Next.js remains self-hostable if needed.
