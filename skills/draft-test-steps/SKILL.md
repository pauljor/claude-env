---
name: draft-test-steps
description: (user) Draft ONE plain-text positive (happy-path) manual test case for a Jira ticket and post it as a comment. Writes no test code and does not transition the ticket. Use when asked for test steps or a manual test case for a ticket without automating it.
argument-hint: <ticket key or URL>
disable-model-invocation: true
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/draft-test-steps`). Begin your first reply with exactly `[user-level skill: draft-test-steps]` on its own line, then continue.

Draft and post the happy-path test case for: $ARGUMENTS

One ticket per run. You only fetch the ticket and post one comment; you write no code, touch no test files, and never change the ticket's status.

1. **Resolve the ticket.** Accept a key, URL or pasted title; if no key can be found, ask. The Jira site and project come from the project `CLAUDE.md`.
2. **Fetch it.** Summary, description, issue type, labels, components and **all comments** as markdown (criteria are often in a comment). Never draft from the summary alone.
3. **Avoid duplicates.** If a plain-text test case or a numbered case breakdown is already commented on the ticket, tell the user (with the comment id if visible) and ask before posting another.
4. **Pick the one positive flow**: the main successful scenario. Do not draft negative or edge cases. If the ticket describes several unrelated positive flows, pick the primary one and say which were left out. If the ticket is too vague to derive concrete steps, say so and ask for detail instead of inventing steps.
5. **Write plain text** (not a Jira table or macro), concrete and QA-executable, naming the real page, button or field where the ticket does:
   ```
   Test Case: <short descriptive name>
   Preconditions: <account or state, omit if none>

   Steps:
   1. <action>
   2. <action>

   Expected Result: <what must be true for the case to pass>
   ```
   Number every step. One case, one Expected Result.
6. **Post** that text, and nothing else, as one comment. If posting fails, say so.
7. **Report** the ticket, the exact case you posted, the comment id (or why it was not posted), and a one-line note if you skipped because a case existed or the ticket was too vague.
