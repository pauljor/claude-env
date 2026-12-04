---
name: automate-ticket
description: (user) Turn a Jira ticket (key or URL) into automated tests that follow the project's own test conventions. Fetches the ticket, keeps only manual cases that PASSED, classifies UI versus API, writes the test, verifies collection, moves the ticket, and comments a short report. Use when asked to automate a ticket, write automated tests for a ticket, or turn test cases into code.
argument-hint: <ticket key or URL | all>
disable-model-invocation: true
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/automate-ticket`). Begin your first reply with exactly `[user-level skill: automate-ticket]` on its own line, then continue.

Automate: $ARGUMENTS

Handle exactly **one ticket per run**. For `all` (every ticket in the project's "ready to automate" status assigned to the user), list the matching tickets and get confirmation, then run this skill for each one **sequentially**, so shared files (fixtures, endpoint registries) and Jira comment order never collide. You write tests only; do not modify application source.

## Project settings (resolve first)
From the project `CLAUDE.md`: the Jira site (cloudId), project key, the statuses used before and after automation (for example "Ready to Automate" -> "AUTOMATING"), the test folders and standards doc, how credentials are supplied, and who the developer is for file headers. Ask once for anything missing.

## 1. Resolve and fetch the ticket
Accept a key, a URL, or a pasted title; if no key can be found, ask. Fetch summary, description, issue type, labels, components and **all comments** (acceptance criteria are often in a comment) as markdown. Do not proceed on the summary alone. If the key does not resolve, search with JQL to help the user find it.

## 2. Keep only PASSED cases
Tickets often list manual cases with a stated result (PASSED / FAILED / BLOCKED / NOT RUN). Automate only cases explicitly **PASSED**, per case, not per ticket. List every skipped case and its status in the report and in the comment; never guess the expected behaviour of an unrecorded case. If the ticket has no per-case breakdown, proceed on its overall scope and say so. If every case is non-PASSED, write nothing and do not transition the ticket.

## 3. Read the conventions fresh
Read, every time, the project's test standards doc, the framework config (registered markers), a neighbouring test, and any memory or notes the project keeps about known UI or API quirks. They are the source of truth, not your memory. Never invent a marker, fixture or selector.

## 4. Credentials
Use real, already-provisioned test accounts from the environment (`.env` via the suite's settings module). Never fabricate an account. Isolate with a dedicated account when a test changes a password or performs a deliberate wrong-credentials login (lockout risk), and say in the report that the account must be provisioned before that test can run for real. Never write a secret into a file.

## 5. Classify: UI or API
Decide like a QA engineer where the risk lives: pages, dialogs, visibility, navigation, client-side validation point to UI; endpoints, status codes, payloads, backend validation, rate limits, tokens point to API. If a ticket spans both, say so and write both or ask which layer.

## 6. Write the test
- **UI:** put it in the existing feature folder, use or add a page object registered as a fixture (never instantiate one inside a test), follow the naming, marker, docstring, selector and assertion-count rules of the standards doc. When you cannot know a real selector, write a marked `TODO(<ticket>): confirm selector against live DOM` instead of guessing, and flag it.
- **API:** register the endpoint in the central endpoint file, add or extend the model and service object, never call the HTTP library directly from a test, take data from the data factory, and keep the minimum assertion count.
- Tests that create data must clean up after themselves.

## 7. Verify
Run **collection only** (for example `pytest <file> --collect-only -q`); do not run against live servers. Fix import, marker and syntax errors yourself.

## 8. Move the ticket
Only after clean collection: read the ticket's current status; if it is not the expected "ready" status, stop and report the real status. Otherwise fetch the live transitions, pick the one whose **target status name** matches, never a hard-coded id, and transition. Report old -> new.

## 9. Comment (short)
Add one scannable Jira comment: classification (one line), files created, the numbered positive-case steps with expected result (positive case only), the run command, and the result (collection pass/fail and the transition). Leave skipped-case detail and placeholders for your report to the user.

## 10. Report
Ticket, classification, files touched, which account each test uses and why, skipped cases and their status, outstanding selector or account placeholders, the run command, collection and transition results, and whether the comment posted. Do not commit; leave that to the user.

When a Zephyr Scale case library is in use, the `zephyr-test-generator` skill can mirror the new test afterwards.
