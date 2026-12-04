---
name: spec-qa-checklist
description: (user) From an existing spec folder (docs/specs/<slug>/), write a QA checklist (qa-checklist.md) in the same folder: prerequisites, test users, checks with expected results per feature area, a permission table, regression, gated checks, open decisions and sign-off. Covers only what the plan builds; items from Blocked or excluded sub-tasks are left out and listed. Use when asked for a QA checklist, test checklist or test plan for a spec or ticket.
argument-hint: <spec folder path | ticket key>
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/spec-qa-checklist`). Begin your first reply with exactly `[user-level skill: spec-qa-checklist]` on its own line, then continue.

Create the QA checklist for: $ARGUMENTS

This skill writes **one document into the spec folder**: `qa-checklist.md`. It does not change application code, tests, tickets or the spec files, and it does not commit or push unless the user asks. Write for testers who have not read the code: plain words, short sentences.

## 1. Find and read the source (read-only)

1. Resolve the spec folder: a path in `$ARGUMENTS`, or `docs/specs/<TICKET-KEY>-*/` for a ticket key (check `CLAUDE.md` for a different specs location). If there is no spec, stop and tell the user to run `spec-plan` first.
2. Read in full: `README.md`, `requirements.md` (acceptance criteria, non-goals, open questions, any alignment or traceability tables), `design.md` (permission matrix, contracts, errors), `tasks.md` (note any "excluded" or "gated" notes) and `estimate.md` if present (first release versus second part).
3. Work out **what is in scope to test**:
   - **First release [R1]**, **second part [R2]** and **gated [Gated]** come from the spec's own MVP / deferred / gated split.
   - **Excluded items:** anything the spec marks as excluded, a non-goal, or belonging to a Blocked or not-aligned sub-task. If the ticket is reachable, check the sub-task statuses (Jira site and connector from `CLAUDE.md` or the project skills; the "Atlassian - Mykmo" connector for `mykmo.atlassian.net`) and treat Blocked sub-tasks as excluded. Never write checks for them; list them once as "not tested".
4. Verify facts you cite (screens, endpoints, roles, messages) against the spec; if the spec and the code disagree, note it in the checklist rather than choosing silently. If the work is not built yet, say that at the top.

## 2. Write `qa-checklist.md`

Header: title, `Status:` (draft if nothing is built or run), source files, how to use it (tick `- [x]`; mark failures with a bug linked to the ticket and the scenario id), and the tag legend **[R1] [R2] [Gated]**.

Sections, in this order (drop one only when it does not apply):
0. **Scope:** what is tested (the sub-tasks that fit) and what is not (excluded, with the acceptance criteria that would come back).
1. **Prerequisites:** the environment and commands from `CLAUDE.md`; the real accounts or services needed (never production credentials); every role and its test user in a table; the test data (objects in each state, two organisations or tenants for cross-tenant checks); how to observe results (API client, console, logs).
2. **One section per feature area**, in the order a user meets them. Each check is one line: `- [ ] **<AREA>-<NN>** [R1] <action>. Expected: <observable result>. (AC#)`. Cover, where relevant: the happy path; each error and refusal the spec defines (exact message or code); each role (allowed and refused); isolation across departments or tenants; empty, invalid and boundary input; failure of the external service mid-action; what the audit or log records; secrets never shown.
3. **Permissions:** the matrix from `design.md` as a role-by-action table, with the rule that every `Y` must work and every `N` must be refused with a clear message and a recorded denial.
4. **Regression:** existing behaviour the change touches, including any contract change the release note must mention.
5. **Gated:** checks that cannot run yet, and what they wait on.
6. **Decisions that change the test plan:** the spec's open questions and which checks each one changes.
7. **Sign-off:** all [R1] items pass or have a linked bug; [R2] items passed or deferred in writing; the real-environment walkthrough recorded in the pull request; tester name, date, environment.

Rules:
- Every check traces to an acceptance criterion or a design rule; do not invent behaviour the spec does not state. A sensible check the spec only implies is tagged `(implied)`.
- Expected results are observable (a message, a status, a record, a value in the external console), never "works".
- Keep ids stable and unique; group by area; aim for about one screen per area.
- No credentials, keys, tokens or personal data in the file; name the kind of secret only.

## 3. Verify before reporting

1. Every acceptance criterion in scope appears at least once; no excluded item has a check; the permission table matches `design.md`; the R1 / R2 / Gated tags match the spec's own split.
2. Ids are unique; every item has an expected result; no secrets were written.

## 4. Report back

The file path; the areas covered and the number of checks; what is excluded and why; the open decisions the checklist depends on; anything the spec and the code or ticket disagree on; what you could not verify. Offer, without doing it, to commit and push the file or attach it to the ticket.
