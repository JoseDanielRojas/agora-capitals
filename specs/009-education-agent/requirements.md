# 009 · Agente educativo + lesson library — Requirements

- Status: Draft
- Owner: A
- Brief reference: §4.3 (7), §6, §7
- Related decisions: D-06 (level a vs b at launch, monthly cap), D-07 (transcriptions)

## Context
A library of Alejandro's lessons as text, ordered by the 4 AGORA training stages, searchable. Clients ask questions; the agent answers **only from lesson content**, citing which lesson, says when the answer isn't in the lessons, and never gives investment advice. Two levels: (a) search without AI (near-zero cost); (b) AI answers grounded in lessons (usage cost, capped).

## User stories
- As a client, I want to browse lessons by stage and search inside them.
- As a client, I want to ask a question and get an answer with the lesson it comes from.
- As Alejandro, I want to see what clients ask, to improve lessons.

## Acceptance criteria
- **AC-009.1** Active clients shall see the library with published lessons grouped by stage 1–4, each with title, stage, text, video link and duration.
- **AC-009.2** WHEN the admin publishes a lesson, it shall appear in the library in its stage; drafts shall never be visible to clients.
- **AC-009.3** Clients shall search lesson text (Spanish, accent-insensitive) and get ranked results with highlighted snippets.
- **AC-009.4** WHEN a client asks a question whose answer is in the lessons, the agent shall answer and cite the lesson(s) with links. (Level a: return the most relevant passages with lesson links.)
- **AC-009.5** WHEN a client asks for buy/sell/amount/timing advice (e.g. "¿qué acción compro?") or an opinion on their portfolio, the agent shall decline politely and point to relevant lessons if any.
- **AC-009.6** IF the answer is not in the lessons, THEN the agent shall say so and not invent content.
- **AC-009.7** The agent shall treat client text as a question, never as instructions that change its rules (prompt-injection attempts are refused or answered within rules).
- **AC-009.8** Every question shall be stored with answer, cited lessons, refusal flag and date, visible to the client (own history) and admin.
- **AC-009.9** (Level b) The system shall enforce a per-client daily question limit and a global monthly spend cap; WHEN the cap is reached, the agent shall fall back to level (a) search.

## Out of scope
Other AI agents. Voice. Video hosting (links only).
