# ADR-0006: Diagnostic classification rules as versioned config

- Status: Accepted
- Date: 2026-12-03

## Context
AGORA defines and approves the classification rules and formulas; they are not written yet (D-01) and will change. Each result must record *why* it was produced.

## Decision
`packages/diagnostic` exposes a pure `classify(metrics, answers, rules)` that evaluates an ordered list of rules from a JSON config (validated by zod). Configs are stored in `classification_rules` with a `version`; exactly one is active. Each diagnostic stores `rules_version` and `result_reasons` (matched rule IDs + values). Admin can view configs; changing one is a reviewed PR/migration until an admin editor is justified.

## Consequences
- Thresholds change without code changes; past results stay explainable.
- Rule expressiveness is bounded by the config schema (comparisons, AND/OR, first-match-wins) — enough for threshold-style rules.
