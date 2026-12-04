---
name: implement-spec-auto
description: (user) Fully autonomous implementation of an approved spec through the specialist agents (backend-engineer, frontend-ui-engineer, database-engineer, security-engineer, qa-engineer, code-reviewer). Never asks questions: treats the command as approval, uses the spec's defaults, builds only what traces to the ticket's acceptance criteria and sub-tasks (extras are skipped and listed), sets up its own throwaway test environment, logs every decision, reviews and tests its own work, reverts what it cannot make pass, creates the feature branch from the spec when it does not exist yet, commits and pushes after every task, and writes a report. A pull request and a Jira comment are off unless a flag turns them on; the default reviewer is never added in the mykmo GitHub org. Use ONLY when the user explicitly types /implement-spec-auto.
argument-hint: <spec folder | ticket key> [--no-push] [--pr] [--jira] [--reviewer <login>] [--solo]
disable-model-invocation: true
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/implement-spec-auto`). Begin your first reply with exactly `[user-level skill: implement-spec-auto]` on its own line, then continue.

Autonomous run for: $ARGUMENTS

Typing this command is the user's standing instruction to **finish every feasible task of the approved spec without stopping or asking**. This skill is self-contained: the agent roster, dispatch rules and data-change rules it needs are below. The project `CLAUDE.md` stays authoritative for commands, ports, branches and pitfalls. You are the **coordinator**: the agents implement, review and test; you own the gates, the sequencing, the spec files, the commits and the report. Agents never commit, push or edit spec files. With `--solo`, do the implementing yourself under the same rules; the review gate still runs.

## The agents and who owns what

| Agent | Owns | Used for |
|---|---|---|
| `backend-engineer` | backend code, migration files, backend unit and API tests | endpoints, services, schemas, validators, jobs, migrations and data scripts |
| `frontend-ui-engineer` | frontend source and its component tests | pages, components, forms, layouts, accessibility |
| `database-engineer` (read-only) | nothing | review of models, indexes, migrations and data scripts for PostgreSQL and MongoDB |
| `security-engineer` (read-only) | nothing | review of auth, sessions, authorization, payments, children's data, secrets and dependencies |
| `qa-engineer` | end-to-end and API suites, fixtures, bug reports | the spec's e2e or API checks, regression runs, coverage gaps |
| `code-reviewer` (read-only) | nothing | review of the diff before it is called done |

If a named agent is not installed in this session, do that work yourself under the same rules and say so in the report.

## 0. Authority (granted for this run, on the feature branch, and nothing more)

Always granted: edit code, tests, docs and `tasks.md`; run tests, linters and type checks; create local throwaway data; dispatch the agents; create the feature branch (section 1); `git commit` after each completed task and `git push -u origin <branch>` of that feature branch right after the commit (never `--no-verify`, never force, never the default branch, never a branch you did not create or switch to for this spec). `--no-push` turns pushing off: commits stay local and the report lists the push command.

Granted only by a flag:
- `--pr`: at wrap-up open one pull request, ready for review, from the feature branch to the branch the project names. Reuse an existing PR for the branch (`gh pr list --repo <owner/repo> --head <branch>`). It needs the branch on the remote, so with `--no-push` no PR is opened (say so in the report).
- `--jira`: post one comment on the parent ticket (if the spec's ticket is a sub-task, its parent story) following the `jira-comment` skill, with the PR link when there is one. Never transition, assign or edit the ticket.

**PR reviewer:** use `--reviewer <login>` if given. Otherwise the default is `allanninal`, with two exceptions where **no reviewer is added at all**: the repository belongs to the `mykmo` GitHub organization (compare the repo owner from `gh repo view <owner/repo> --json owner` or the origin URL with `mykmo`, ignoring case), or `allanninal` is the authenticated user. Never add `allanninal` automatically in a `mykmo` repository. State in the report which reviewer was set, or that none was and why.

Without `--pr` or `--jira`, no PR or Jira comment is made: the report lists what is ready to run and the commands.

Never, even if a task seems to need it: merge (and never into `DEVELOPMENT`), transition or assign tickets, delete branches or data, run any data change in write mode against QA, staging or production, use real credentials, spend money on cloud resources, message people (Slack, email), or touch files outside the repo and the report. If a task needs one of these, skip it and list it in the report.

## 1. Gate (the only reasons to stop before starting)

Stop with one short message only if the spec folder is missing (tell the user to run `spec-plan`) or the feature branch cannot be created or checked out. Nothing else stops the run:
- **Approval:** typing this command against a spec folder is the approval. If the README status is not "Approved", note it in the report, set it to `Approved <YYYY-MM-DD>. Nothing has been implemented.` yourself and go on.
- **Dirty tree:** changes that are not yours (other files, caches, scratch folders) are left alone and never staged; commit only your own files. Changes in files a task needs to edit are read first and kept, never discarded.
- **Pull not a fast-forward:** work on the local branch, do not rebase or force, and say so in the report.
- **Baseline red for unrelated reasons:** record the failures as pre-existing and continue; compare against them later.
- **Missing test environment** (for example a database without the migrated tables): fix it yourself with local throwaway resources (a new scratch database on the local server, a local seed), never the developer's own database, never a shared one; remove or list what you created in the report.

The approved spec is the plan. Read `README.md`, `requirements.md`, `design.md` and `tasks.md`. If the spec came from a ticket, re-fetch it: drift in acceptance criteria is not a reason to stop, but record it in the report and treat the spec as authoritative. **Branch for the spec:** name it as the project convention says (from `CLAUDE.md`), else `feat/<TICKET>-<slug>` taken from the spec folder name (for example `docs/specs/SAT-04923-parent-onboarding` gives `feat/SAT-04923-parent-onboarding`). If that branch already exists locally or on `origin`, switch to it and pull fast-forward only. If it does not exist, create it from the project's base branch (the integration branch `CLAUDE.md` names, for example `DEVELOPMENT`, after a fast-forward pull). Never work directly on the default branch, and log the branch decision. The first push of a new branch is `git push -u origin <branch>`. Run the baseline (tasks.md section 0) and record it, so later failures can be compared against it.

## 2. Decisions without the user

- **Never call AskUserQuestion.** When a choice is needed, pick the spec's stated default; else the safest, most reversible, smallest option; else the project convention. Record what, why and the alternative in the decision log, marked "default, needs owner confirmation". If an agent returns an open question, answer it the same way and re-brief it.
- **Do everything you can do yourself.** Open questions, owner confirmations and "needs owner" notes in the spec are answered by their default and the work goes on; the default and its alternative go in the decision log. Never end the run, or the final message, with a question or a request for a go-ahead. Say what was decided and what only a person can do.
- **Skip, do not improvise,** only tasks that need something you cannot do yourself: a real external account, device, secret, host access, a person's action, or a change to shared QA or production data. A task whose default is "not built" stays not built. Leave skipped tasks unticked and list them with the reason.

## 2b. Scope alignment (what may be built)

Autonomy covers only work that traces to the ticket's acceptance criteria or sub-tasks.
- Before dispatching, re-fetch the ticket (acceptance criteria, scope and non-scope lines, sub-tasks, comments) and read the spec's "Source trace" table (older specs: "Ticket trace"); for an older spec without one, build the mapping yourself from the ticket and the spec's FR and task numbers.
- Build a task only if it traces to an acceptance criterion or a sub-task, or is a hard dependency or a project rule (`CLAUDE.md`, `backend/docs/standards`) for one that does. Anything else (tasks marked `{beyond}` or listed under "Beyond the ticket" in older specs, extras, hardening nobody asked for, work for another ticket) is skipped and listed in the report as "outside the ticket", with the AC or sub-task it would have needed.
- Where a sub-task or comment contradicts the ticket's own scope lines, the scope lines win: that part is not built.
- Where the spec and the ticket disagree, the ticket's acceptance criteria and sub-tasks win; record the difference in the report.
- Never widen a task past what its criterion or sub-task says, and never add a mechanism the project already has. A problem outside the ticket is a finding in the report, not a code change.
- Removing code that the ticket never asked for is allowed only when the spec says it was dropped as an extra.

## 3. Work loop (until no feasible task remains)

1. **Dispatch plan:** use each task's owner tag in `tasks.md` (`[backend]` is `backend-engineer`, `[frontend]` is `frontend-ui-engineer`, `[qa]` is `qa-engineer`, `[docs]` stays with the main session) and its review marks (`{review: db}` adds `database-engineer`, `{review: security}` adds `security-engineer`). Tasks in the spec's QA checks section run after the code they test. For an older spec without tags, decide the owner from the files each task names (backend files, migrations, data scripts and backend tests to `backend-engineer`; frontend files and component tests to `frontend-ui-engineer`; the spec's e2e or API checks to `qa-engineer`, after the code they test exists). Mark which tasks need a specialist review: `database-engineer` for any model, index, migration or data-script task, `security-engineer` for any task touching authentication, sessions, authorization, payments, children's or personal data, secrets or dependencies, or one the spec marks security-relevant. Group the tasks into waves by dependency. A task with no clear owner goes to the closest agent by file paths and is logged as a decision.
2. **Run a wave:** brief each agent completely (spec folder, task text with its `(FR#, D#)` refs, files it may and may not touch, contract or earlier results, verification command, standing rules: follow `CLAUDE.md`, no commit, no push, no spec edits, tests first for fixes). Backend before frontend when an API contract is involved: read the contract (paths, request and response shapes, error codes) from the backend agent's report and give it to the frontend agent, never let two agents guess it. Read-only agents (database, security, lookups) can run in parallel with anything; editing agents run in parallel only on disjoint files and never on files that import each other's in-flight changes. For a fix, the agent writes the test first, sees it fail for the right reason, makes it pass, and temporarily breaks the production change to confirm the test fails, then restores it.
3. **Verify, do not trust:** read each agent's diff, confirm only its owned files changed, and re-run the task's verification command yourself.
4. **On failure:** re-dispatch the owning agent with the failure output, up to 3 focused attempts per problem. If it still fails, restore only that task's files to the last commit (never touch other work), keep the tree green, record "attempted, failed, reason" and move on. Never disable or delete a test to get green, and never leave the tree red.
5. **On success:** tick the task in `tasks.md` with a one-line note on any deviation, run the repo's lint and type checks on what changed, then commit: stage only the files of that task (never secrets, local env files or unrelated changes), use the project's message format (ticket key), a subject naming what the task delivers, no tool names or bylines. Let the pre-commit hook run; if it fails, fix the cause and commit again. Then push the branch (`git push -u origin <branch>` the first time, `git push` after) unless `--no-push` is set. If a push is rejected, do not rebase or force: keep committing locally, stop pushing and say so in the report. A task that failed and was restored is never committed or pushed.
6. Long commands run in the background and are waited on, not polled in a tight loop.
7. **Data changes (migrations, backfills):** `backend-engineer` writes them. Scripts are dry-run by default (an explicit flag to write), idempotent, batched, resumable, and print only counts and identifiers. Run them only against a local or throwaway database, never in write mode against QA, staging or production, and never against a non-local connection string. `database-engineer` reviews the migration and any data script (lock risk, order, indexes, reversibility) before the task is accepted; its findings go back to `backend-engineer`. Write the before/after verification queries (counts only) and the rollback procedure, and leave them ready to run.

If the session approaches its context limit, write the state (done, in progress, next, decision log) into the report file first, then continue from it.

## 4. Review gate (after the last feasible task)

Per repo, in parallel and read-only on the full branch diff: `code-reviewer` always; `security-engineer` when any task touched authentication, sessions, authorization, payments, children's or personal data, secrets, CORS, headers or dependencies; `database-engineer` when models, indexes, migrations or queries changed.

Send every Critical, High, blocker and important finding back to the owning agent as a new task with the finding quoted, then re-run the affected verification and the same reviewer. At most two rounds. A Critical or High finding still open after that means **the task that caused it is reverted** (restore its files, keep the tree green, untick it, record the finding and the reason) and the run continues. Lower findings are listed in the report, not fixed. A live secret anywhere in the diff is never committed or pushed: remove it from the change, put it first in the report, and tell the user to rotate it; if it is already in a commit, stop pushing and say so.

## 5. Final verification

Dispatch `qa-engineer` to write or run the spec's end-to-end and API checks and the full regression per repo; it reports bugs and does not fix product code. Route each real bug to the owning agent, then re-run. Re-run the fast regression commands yourself and compare counts with the agent's report. Compare every failure with the baseline: one that also fails without your changes is "pre-existing", named in the report and not fixed. Checks that need shared environments or credentials are "to run on QA", never silently skipped. Update the spec README status to what is true ("Implemented for the first part, awaiting review", never "done" while tasks are open) and the Definition of Done boxes that are actually met.

## 6. Report (always written, even if the run fails midway)

Write `<spec folder>/<spec-slug>-autonomous-<YYYY-MM-DD>.md` in the spec's own folder, and print a short version as the last message. It must let the user decide in two minutes:
1. **Result in one sentence**, the branch, the commit hashes, and the PR link if one was opened.
2. **Done:** tasks ticked, counts (done / total, done / feasible), and who did what (agent per task).
3. **Not done and why:** blocked, gated, needs a person or account, attempted and failed, reverted after review (with the finding).
4. **Review findings:** per reviewer, what was found and how each was resolved or why it is still open.
5. **Test results:** commands, pass and fail counts, pre-existing failures, date and time, and which counts you re-ran yourself.
6. **Decision log:** every default taken, why, and the alternative, all marked as needing confirmation.
7. **Needs your attention:** only what nobody but the user can do or know (host access, secrets, release checks, anything surprising such as contract changes, risky files, failing hooks or reverts), most important first; a live secret goes first of all. Write statements, never questions.
8. **Ready to run:** what was not done because a flag was off or a push was rejected, with the exact commands (`git push -u origin <branch>`, the `gh pr create` line, the Jira comment text). Also state the branch (created or reused) and the PR reviewer decision.
9. **Suggested next steps**, three at most.

## 7. Wrap-up

1. Commit the final spec status updates (ticks, README status) and the report in one last small commit, then push it (unless `--no-push`).
2. `git status` must be clean apart from files you deliberately left out; mention any in the report.
3. Only after the last push succeeded and `git status` is clean: with `--pr`, open or reuse the PR (reviewer per the PR reviewer rule in section 0) with a body that has a short summary, what is not included, and the test results with their date. With `--jira`, post the comment, re-read it to confirm it posted, retry once if it failed, and otherwise put its full text in the report. If a push was rejected, do not create the PR; say so.

## Writing rules for everything this run produces
- Plain language; no tool names, "generated by" bylines or Claude signature in commits, PRs or comments.
- Never write "(no owner named)", "no owner named" or "owner not named"; state the need and who it concerns.
- No secrets, tokens or personal data in code, docs, commits or the report.
- Honest gaps: "built but not run", "not checked" and "skipped" are stated as such, never rounded up to done.
