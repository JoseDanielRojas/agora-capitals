# ADR-0005: Spec-driven development

- Status: Accepted
- Date: 2026-12-03

## Context
Two developers in parallel, heavy use of AI coding agents, a business owner who approves rules. We need a shared, reviewable source of truth before code.

## Decision
Every feature has `specs/NNN-slug/{requirements,design,tasks}.md` governed by `specs/constitution.md`. Requirements use user stories + EARS-style acceptance criteria; design covers data, APIs, UI and tests; tasks are small, ordered, with IDs and "done when" lines. Spec PRs merge before code PRs. The layout is compatible with GitHub Spec Kit and Kiro-style workflows, so either tool (or Claude Code with `CLAUDE.md`) can drive it.

## Consequences
- Slightly more upfront writing; far less rework and fewer merge conflicts.
- Acceptance criteria trace directly to tests.
