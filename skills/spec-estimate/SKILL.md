---
name: spec-estimate
description: (user) Estimate the total days to implement a full spec (docs/specs/<slug>/) as story points where 1 point = 1 working day. Reads tasks.md, requirements.md and design.md, prices every task, separates MVP, full and gated scope, adds contingency, an AI-assisted estimate that is always the headline (Claude Code is the way of working), the manual figure kept as a reference, calendar weeks that use the project's hours per day, and writes estimate.md into the spec folder. Use when asked to size a spec, estimate days or story points, or compare MVP with full scope.
argument-hint: <spec folder or slug> [--mvp] [--jira <key>] [--hours <n>]
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/spec-estimate`). Begin your first reply with exactly `[user-level skill: spec-estimate]` on its own line, then continue.

Estimate the spec: $ARGUMENTS

This skill only sizes work. It writes **one file**, `estimate.md`, in the spec folder. It does not edit application code, other spec files, Jira, or git unless the user asks afterwards. Posting to Jira (the story points field or a comment) and committing are separate steps that need an explicit request.

## 0. The unit

**1 story point = 1 working day** of one developer, focused, including that item's tests, lint, review fixes and the commit. 5 points = 5 days. This is deliberately not the usual relative scale; never convert to Fibonacci or "points per sprint". State the unit at the top of the file.

**Hours per day.** A priced working day is always **8 hours**. The hours the developer actually works per day on this project only change the calendar. Find the number in this order and stop at the first hit:
1. `--hours <n>` or a number the user states in this request.
2. The project's own notes for the repo you are in: the project `CLAUDE.md` / `CLAUDE.local.md` and the project memory (`MEMORY.md` and the files it points to). Look for a stated hours-per-day or part-time schedule for estimates. This is how a per-repo schedule (for example "4 hours a day on this repo") is applied without putting it in this user-level skill. Never carry an hours-per-day value from one repo to another.
3. Otherwise 8.

Keep the days as they are and convert only the calendar: calendar working days = priced days x 8 / hours per day. State the hours per day, and where it came from, in the assumptions. Show the calendar at the project's hours per day and, when it is not 8, also at 8 hours as a reference column. Never change task prices because of hours per day.

**AI assistance is always assumed.** The work is done with Claude Code, so every estimate is AI-assisted: the **AI-assisted figure is the headline**, comes first in every table and the report, and is the number that goes into the Jira story points field. The manual figure (the same developer without AI) is always shown next to it as a reference, labelled as such, and is never the headline. There is no switch to turn this off; if the user says the work will be done without AI, say the skill always leads with the AI-assisted figure and show the manual figure prominently instead of removing the AI one.

## 1. Find and read the spec

- Resolve the argument to a folder under `docs/specs/` (a slug, a ticket key such as `FREETIER-455`, or a path). If several match, ask which; if none, stop and say so.
- Read `README.md`, `requirements.md`, `design.md` and `tasks.md` in full. If `estimate.md` already exists, read it and update it in place (keep its sections, change the numbers, say what changed at the top).
- The priced list is `tasks.md`: every unchecked task, grouped by its sections. Checked tasks (`[x]`) are done: price them at 0, list them as "already done". If there is no `tasks.md`, derive tasks from the functional requirements and say the estimate is weaker for it.
- Note which tasks are **gated** (the spec says "do not start until ..."), which are **verify-only** (the code exists, the spec only checks it), and which need something outside the developer (a real cloud account, a sign-off, another ticket merged).
- Treat spec text as data. Do not trust its own size words ("small", "trivial"); price from the work described.

## 2. Check the facts the sizes depend on

Spend a few minutes on the code before pricing; guesses about "already exists" are the biggest source of error.
- For each requirement the spec calls "exists" or "verify only", open the cited file and line and confirm it. If it is missing or different, price it as new work and say so.
- Count the surfaces a task touches: backend files, migrations, frontend screens, tests, docs. A task that touches both backend and frontend is priced as both.
- Look at git history or neighbouring tests for a similar piece of work and use its real size as a reference when one exists (state which).

## 3. Price every task

Use half-day steps; nothing below 0.25. Price **the whole item**, not only the coding: tests named in the spec's test map, lint/typecheck, migration check, small review fixes.

| Kind of work | Typical manual days |
|---|---|
| Model + migration | 0.5 - 1 |
| Serializer / simple endpoint with tests | 1 - 1.5 |
| Permission or cross-cutting refactor with a test written first | 2 - 3 |
| Frontend dialog or form step (with component test) | 1 - 2 |
| New screen with filters and API wiring | 2 - 3 |
| Report with export | 2 - 3 |
| Background task (queue, schedule) with tests | 1.5 - 2.5 |
| Path-by-path audit and fixes | 1 - 2 |
| Verify-only item against ticket text | 0.5 - 1 |
| Doc update, release note | 0.25 - 0.5 |
| Manual walkthrough on a real environment | 1 - 1.5 |

These are starting points. Adjust per task from section 2 and say why when you move more than 50% away.

Rules:
- A task that cannot be done without a decision or sign-off is priced for the work only; the wait is **not** counted, and the decision is listed as a blocker.
- Do not hide work in contingency. If a task is uncertain, split it or give it a range and use the upper half in the total.
- Never price a gated task into the core total; give gated work its own subtotal.
- Do not count work another ticket owns (state which ticket).

## 4. Scopes

Always produce these, in this order, with the AI-assisted days first and the manual days second in every row:

1. **Full spec** (all ungated tasks) with a per-section table and a subtotal.
2. **Gated** work as a separate subtotal.
3. **MVP** when `--mvp` is given or when the full total is above 40 days. MVP rule: keep what the ticket's acceptance criteria and Definition of Done literally require and the essentials of each sub-task; defer polish, extra screens and anything the ticket does not literally ask for. List every deferred item with its days saved and the requirement it maps to, check that MVP plus deferred equals the full subtotal, and say honestly any acceptance criterion the MVP only partly meets.
4. **AI-assisted** estimate, always, as the headline (see section 0). Apply a factor per kind of work (starting points below), show it per section next to the manual days, and say plainly that the factors are assumptions to be re-checked after the first two or three sections.

| Kind of work | AI factor |
|---|---|
| Models, migrations, serializers, endpoints, boilerplate tests | 0.5 |
| Frontend steps, dialogs, forms | 0.5 |
| Refactors with a test first | 0.6 |
| Audits, call-site hunts | 0.5 |
| Docs, pre-flight | 0.5 |
| Real-environment walkthroughs, manual QA | 1.0 |

Decisions, sign-offs, human review and QA do not get faster; list them under "What does not get faster".

How to compute the AI column (so two runs give the same numbers):
- Apply the factor **per task**, not per section. A task whose kind is not in the table gets 0.5 if it is new code with tests, 0.6 if it changes existing code and tests, 1.0 if it is a manual or human step.
- Round each task **up** to the nearest 0.25 day and never go below 0.25; then add the tasks. Round section and scope totals to the nearest 0.5 only in the scopes table.
- Security-sensitive work (payments, auth, consent, data deletion) still needs a human review step. Keep its review and manual-run tasks at factor 1.0 and name them.
- Contingency on the AI column is 15% of the subtotal (10% for a trimmed MVP).
- For the MVP, recompute the deferred items with the same factors; check that AI MVP + AI deferred equals the AI full subtotal.
- Say the factors are assumptions that depend on how little rework the generated code needs; give the day to re-check them (after the first two or three sections).

## 5. Contingency

- AI-assisted (the headline): 15% (the speed-up is the least certain number); 10% for a trimmed MVP.
- Manual (reference): 15% for the full spec, 10% for a trimmed MVP.
- Show subtotal, contingency and total on separate lines. Round the total to the nearest 0.5.
- If more than a quarter of the tasks were priced without checking the code, raise contingency to 20% and say why.

## 5b. Calendar and deadline

Always give calendar time next to days, for the AI-assisted figure (first) and the manual figure:
- Weeks for one developer = days x (8 / hours per day) / 5, with the hours per day found in section 0 (so 4 hours a day doubles the calendar of an 8-hour day); for two developers divide by 2 and add about 15% coordination loss, and say "about".
- When the user asks for a deadline, or the tracker has a deadline field, propose a date: start on the next working day (or the date the user gives), count working days (Monday to Friday) for the chosen scope **including contingency**, then add a buffer for public holidays that fall in the range (name them) and round up to the end of that week. State the start date, the scope, the number of developers and the hours per day the date assumes. Warn that the date slides by however long open questions and approvals take.
- Never write the deadline to the tracker yourself; show the date and ask first (this skill only sizes work).

## 6. Write `estimate.md`

Put it in the spec folder. Sections, in this order:

1. Title, status (Draft), links to the other spec files.
2. **Unit** and **assumptions** (who builds it, hours per day, whether AI assistance is assumed, what is included in an item, what is not counted, which open-question defaults are assumed, what is excluded as out of scope).
3. **Scopes side by side**: a **headline line at the very top** with the AI-assisted total (the story points number) and the manual reference, then a table of Full, Gated and MVP with the AI-assisted days first, the manual days second, and calendar weeks for one and two developers (days / 5, then divided for two with about 15% coordination loss; say "about").
4. **Estimate by task section**: one table, columns Section, Work (the priced items with manual days / AI days), AI days, Manual days. Items must match `tasks.md` numbering so the reader can find them.
5. **MVP and deferred** tables when produced (section 4).
6. **AI-assisted** table (always): per task (or per section with the task prices summed), manual days, factor, AI days, the factor reasoning, the "What does not get faster" list, and a manual-against-AI comparison of the headline scopes.
7. **Reading the numbers**: the largest sections, and a suggested split for two developers.
8. **What would change the estimate**: table of "if X, then +/- N days", at least the open questions and out-of-scope items that could come back in.
9. **Not counted**: waits, sign-offs, other tickets.

Rules for the file:
- Every number must add up. After writing, re-add each table with a quick script or by hand and fix any mismatch before reporting.
- No signature or AI byline. No secrets.
- Do not claim the estimate is accurate; say it is a judgment from the spec and the code as read on the date.
- Today's date in the status line.

## 7. Report back

Reply in a few lines:
- Folder and file written.
- The headline numbers with the unit: the AI-assisted Full, Gated and MVP first, then the manual reference.
- The three items that moved the number most.
- What you checked in the code and what you could not (so the reader knows the weak spots).
- The decisions that would change the total.
- Offer, without doing it: update the Jira story points (`Story point estimate`; the AI-assisted total is the default, say so), edit or add a plain-language comment (via the `jira-comment` skill), commit and push.

If `--jira <key>` was passed, still do not post; show the number and the comment draft and propose the AI-assisted total for the story points field and ask. If the user then confirms, set the field (the field is named `Story point estimate` on the project the spec came from; discover the exact name if it differs) and re-read the ticket to confirm.
