---
name: spec-done-check
description: (user) Report clearly which items of a spec (docs/specs/<slug>/) are done, leaving manual and automated testing out of the list and the counts. Verifies every ticked item against the code and git instead of trusting the tick. Read-only, runs no tests. Use when asked what is done, finished, implemented or completed in a spec, or "what's done excluding tests / QA".
argument-hint: <spec folder path | ticket key>
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/spec-done-check`). Begin your first reply with exactly `[user-level skill: spec-done-check]` on its own line, then continue.

Report the done items of: $ARGUMENTS

Read-only. Do not edit any file, tick any task, run any test suite or end-to-end run, commit, push or post anything. Never print a secret or the value of an environment variable.

## 1. Find the spec

1. A path in `$ARGUMENTS`, or `docs/specs/<TICKET-KEY>-*/` for a ticket key (the project's `CLAUDE.md` may name another location). With no argument, use the spec that matches the current branch name; if none or several match, ask which one.
2. Read `tasks.md` in full, then `README.md`, the newest run report and `requirements.md` if present. With no `tasks.md`, use the acceptance criteria as the item list and say so.

## 2. Leave testing out

Exclude from the list and from every count:

- manual testing: walkthroughs, QA checklists, checks in a browser or against a real environment, sign-off;
- automated testing: writing, updating or running unit, component, API or end-to-end tests, baseline runs, full-suite verification tasks;
- a Definition of Done item that only repeats the above.

Judge a mixed task (code plus its tests) on the non-test part only. A test fake or fixture that is the whole task counts as testing. Migrations, settings, docs, spikes, tenant or console set-up and type check, lint or build fixes are not testing; keep them.

## 3. Verify each remaining item

A tick is a claim, not proof. For every non-test item, ticked or not:

1. Find the evidence in the code: the file, symbol, route, migration, setting or doc section the task names (`path:line`), and the commit on the branch (`git log <base>..HEAD`; base from `CLAUDE.md`, else the repo's default branch).
2. Give one verdict:
   - **Done**: the evidence covers the whole task.
   - **Partly done**: say exactly what is missing.
   - **Not done**: nothing found. If it is ticked, flag it as "ticked but not found".
3. An unticked item that the code already satisfies is **Done**, flagged "not ticked".
4. Work that cannot be seen in the repo (a dashboard or account set-up, a message, an approval) is **Cannot verify**; say who can confirm it. Do not count it as done.
5. Read the task's **Note** lines and report any that narrow what was built (kept for later, deviation from the spec).

For a long spec, check by section; do not skip items or infer a verdict for one from its neighbours.

## 4. Open questions

Read the open questions, decisions to confirm and unresolved notes in `requirements.md`, `design.md`, `tasks.md` and the newest run report. Include a question only when it is needed, meaning it is still unanswered **and** at least one of these is true:

- it blocks or could change an item that is not done, partly done or cannot be verified;
- a done item was built on a default the owner has not confirmed, so the answer could change that code;
- it blocks release (go-live, a shared database, a legal or vendor approval).

Check the code, git and later spec notes first: a question they already answer is closed and is left out. A recorded default is not an answer. Do not invent new questions.

## 5. Report

Answer in chat, in plain words, in this order:

1. **One line:** `<N> of <M> non-test items done` for the spec, plus where the code is (branch, PR number and state if `gh` can read it).
2. **Done:** a table with columns Task, What is in place, Evidence. One row per item, in spec order. "What is in place" says the outcome, not the task text copied.
3. **Partly done, not done, cannot verify:** short table with what is missing. Drop the section if empty.
4. **Mismatches with the tick marks:** ticked but not found, or done but not ticked. Drop if empty.
5. **Open questions:** table with columns Question (with its id), Default taken, What it blocks or could change, Who can answer. Drop the section if section 4 leaves none.
6. **Left out:** one line naming the excluded test task numbers and stating that no tests were run, so "done" means the code is there, not that it was proven to work.

A serious problem noticed on the way (a committed secret, a destructive migration) gets one line at the top, without printing any secret value. Do not turn the report into a code review.
