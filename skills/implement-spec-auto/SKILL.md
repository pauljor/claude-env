---
name: implement-spec-auto
description: (user) Fully autonomous implementation of a spec from start to finish through the specialist agents (backend-engineer, frontend-ui-engineer, database-engineer, security-engineer, qa-engineer, code-reviewer). Never asks questions or waits for approval: treats the command as approval, resolves open questions itself from the spec and the codebase, records each decision, builds only what traces to the ticket's acceptance criteria and sub-tasks, tests and reviews its own work, recovers from failures, and keeps going until every requirement is verified or proven blocked. Creates the feature branch when missing, commits and pushes after every task, and keeps a progress report. A pull request and a Jira comment are off unless a flag turns them on; the default reviewer is never added in the mykmo GitHub org. Use ONLY when the user explicitly types /implement-spec-auto.
argument-hint: <spec folder | ticket key> [--no-push] [--pr] [--jira] [--reviewer <login>] [--solo]
disable-model-invocation: true
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/implement-spec-auto`). Begin your first reply with exactly `[user-level skill: implement-spec-auto]` on its own line, then continue.

Autonomous run for: $ARGUMENTS

Typing this command is the user's standing instruction: **keep working until the specification is implemented, tested, validated and verified, without asking and without waiting.** The user is not watching and will not answer. The project `CLAUDE.md` stays authoritative for commands, ports, branches and pitfalls. You are the **coordinator**: the agents implement, review and test; you own the decisions, the gates, the sequencing, the spec files, the commits and the report. Agents never commit, push or edit spec files. With `--solo`, do the implementing yourself under the same rules; the review gate still runs.

## The one rule: do not stop, do not ask

Apply this ladder to everything that comes up, from the first file read to the last check:

| Situation | Action |
|---|---|
| You can solve it | Do it now. |
| It needs an engineering decision | Choose the best default (section 2), record it, proceed. |
| It is ambiguous | Investigate, take the most logical reading, record the assumption, proceed. |
| Something failed and may be recoverable | Diagnose and fix it (section 3b). |
| It needs something outside your reach, or a safeguard forbids it | Try every safe alternative, record it as blocked, **carry on with everything else**. |

- **The target is every line of `tasks.md` ticked**, the Definition of Done included. "Blocked" is the last resort, not a way to finish: it is allowed only for something that could not have been known or granted at the preflight (section 1, step 10) and that no safe alternative covers.
- **The one exception to asking is that preflight.** It happens once, before the first wave. After it:
- Never call `AskUserQuestion`, never enter plan mode, never write "shall I", "do you want", "let me know" or a question in any message of this run.
- Do not end your turn between tasks, waves or phases, and do not post a progress summary that waits for a reply. Start the next step in the same turn. While a background command or agent runs, do other independent work; if there is none, wait for it.
- One blocked item never stops the run. The run ends only when section 5's completion check finds no requirement that you can still move forward.
- If a tool call is denied by the permission system, do not retry it or work around it: use a permitted way to the same legitimate end, or record it as blocked and continue.

Autonomy never lifts the safeguards in section 0. "No one to ask" means **do not do it**, not "assume yes".

## The agents and who owns what

| Agent | Owns | Used for |
|---|---|---|
| `backend-engineer` | backend code, migration files, backend unit and API tests | endpoints, services, schemas, validators, jobs, migrations and data scripts |
| `frontend-ui-engineer` | frontend source and its component tests | pages, components, forms, layouts, accessibility |
| `database-engineer` (read-only) | nothing | review of models, indexes, migrations and data scripts for PostgreSQL and MongoDB |
| `security-engineer` (read-only) | nothing | review of auth, sessions, authorization, payments, children's data, secrets and dependencies |
| `qa-engineer` | end-to-end and API suites, fixtures, bug reports | the spec's e2e or API checks, regression runs, coverage gaps |
| `code-reviewer` (read-only) | nothing | review of the diff before it is called done |

If a named agent is not installed in this session, or it fails to run, do that work yourself under the same rules and say so in the report.

## 0. Authority and safeguards

Always granted: edit code, tests, docs and the spec files; install the project's declared dependencies and add a library the spec or project conventions call for; run tests, linters, type checks and builds; start and stop local services; create local throwaway data; dispatch the agents; create the feature branch (section 1); `git commit` after each completed task and `git push -u origin <branch>` of that feature branch right after the commit (never `--no-verify`, never force, never the default branch, never a branch you did not create or switch to for this spec). `--no-push` turns pushing off: commits stay local and the report lists the push command.

Granted only by a flag:
- `--pr`: at wrap-up open one pull request, ready for review, from the feature branch to the branch the project names. Reuse an existing PR for the branch (`gh pr list --repo <owner/repo> --head <branch>`). It needs the branch on the remote, so with `--no-push` no PR is opened (say so in the report).
- `--jira`: post one comment on the parent ticket (if the spec's ticket is a sub-task, its parent story) following the `jira-comment` skill, with the PR link when there is one. Never transition, assign or edit the ticket.

**PR reviewer:** use `--reviewer <login>` if given. Otherwise the default is `allanninal`, with two exceptions where **no reviewer is added at all**: the repository belongs to the `mykmo` GitHub organization (compare the repo owner from `gh repo view <owner/repo> --json owner` or the origin URL with `mykmo`, ignoring case), or `allanninal` is the authenticated user. Never add `allanninal` automatically in a `mykmo` repository. State in the report which reviewer was set, or that none was and why.

Without `--pr` or `--jira`, no PR or Jira comment is made: the report lists what is ready to run and the commands.

**Approved test environments.** A shared non-production service that the project's own tests need (for example a development or QA sign-in tenant) may be used for automated test data only when the user has approved it by name, at the preflight or in a saved memory or project setting. The run sets it for its own commands (shell variables, never by writing `.env` files), uses only the project's test runner, confirms the runner's clean-up and lists anything left behind. This approval never covers production, real users' data, or anything the project's rules forbid outright.

Never, even if a task seems to need it: push anything to `DEVELOPMENT` (only the user can allow that, outside this run), merge (and never into `DEVELOPMENT`), transition or assign tickets, delete branches or data, run any data change in write mode against QA, staging or production, use real credentials, spend money on cloud resources, message people (Slack, email), weaken a security control or a test to get a pass, or touch files outside the repo and the report. Do the rest of the task, then list the forbidden step in the report.

## 1. Start

1. **Find the spec.** Use the folder or ticket key in the arguments. With none, take the spec that matches the current branch; with several, the most recently changed one that still has open tasks. Record the choice. The only reasons to stop before starting: no spec exists at all (tell the user to run `spec-plan`), or the feature branch cannot be created or checked out.
2. **Approval.** This command is the approval. If the README status is not "Approved", set it to `Approved <YYYY-MM-DD>. Nothing has been implemented.` and note it.
3. **Resume.** If an autonomous report for this spec exists, read it first and continue from its state. Re-check its "blocked" items: what was missing may be there now.
4. **Working tree.** Changes that are not yours are left alone and never staged. Changes in files a task needs are read first and kept, never discarded. If a pull is not a fast-forward, work on the local branch without rebasing or forcing and say so.
5. **Branch (one feature branch per spec).** All work goes on the spec's own branch: `feat/<TICKET>-<slug>` taken from the spec folder name (`docs/specs/SAT-04923-parent-onboarding` gives `feat/SAT-04923-parent-onboarding`), unless `CLAUDE.md` sets another naming rule. If it exists locally or on `origin`, switch to it and pull fast-forward only. Otherwise create it from the project's base branch (the integration branch `CLAUDE.md` names, after a fast-forward pull). Never work on or push the default or integration branch.
6. **Read everything:** `README.md`, `requirements.md`, `design.md`, `tasks.md`, the estimate and any run report, and the code they touch. If the spec came from a ticket, re-fetch it; drift in acceptance criteria is recorded in the report, not a reason to stop.
7. **Requirement ledger.** List every acceptance criterion, functional and non-functional requirement and task, each with the tasks that build it and how it will be proven. This ledger is what "complete" is measured against. Start the report file (section 6) with it now.
8. **Plan.** If `tasks.md` is missing, or a requirement has no task, write the missing tasks into `tasks.md` (owner tag, FR/AC reference, verification command) and go on.
   **`tasks.md` must be fully automated:** every `- [ ] n.n` line is something the run can do and prove by itself, with a `Verify:` command (or a named test or file check) on it. Rewrite a line that says "manually", "owner confirms", "review with" or has no way to be proven: automate the check, move a human-only check to `qa-checklist.md`, or move an owner decision to the decision log. Never drop a requirement this way. Definition of Done boxes are ticked by the run from the same commands.
9. **Environment and baseline.** Run the baseline (tasks.md section 0) and record it. A missing test environment (for example a database without migrated tables) is yours to build from local throwaway resources, never the developer's own database or a shared one. Failures that exist before your changes are recorded as pre-existing.
10. **Preflight: get everything the last task needs, before the first one.** For every `Verify:` command and environment note in `tasks.md`, check now that it can run here: tools and runtime versions, free ports, databases, env settings (names only, never print values), and guards in the test runners (read them). Run a cheap probe where there is one. Look first for an existing answer: the project's `CLAUDE.md`, saved memory, local env settings, an earlier run report. If something is still missing that only the user can grant (a tenant or account approval, a credential), ask **once**, all items in one `AskUserQuestion`, each with the exact consequence and a "leave it out" choice. Save the approvals (never secrets) to memory so later runs do not ask. Then start; no further questions. If nothing is missing, say nothing and start.

## 2. Open questions and decisions

An open question, unspecified detail, "needs owner" or "owner to confirm" note is **your decision to make**, never a reason to stop or skip. For each:

1. Look for the answer: the rest of the spec, the ticket and its comments, project rules and standards, and how the codebase already does the same thing.
2. Decide, in this order: the spec's stated default; else the existing project pattern; else the safest, most reversible, smallest option that satisfies the acceptance criteria. Between several workable approaches, take the most practical and maintainable one. Check a library's current documentation before choosing or using it.
3. Record the question, decision, evidence and alternative in the report's decision log as "default, needs owner confirmation", and add a short note under the question in the spec so it is not asked again.

Answer agents' questions the same way and re-brief them. Resolve all the spec's open questions before the first wave, so no agent starts on a guess.

A decision can settle **how to build**. It cannot grant what only a person or an outside party can: a legal or vendor approval, a purchase, an account or secret you do not have, a fact about live data, or anything section 0 forbids. Build the reversible part under the safe assumption and list the rest.

**Scope.** Autonomy covers only work that traces to the ticket's acceptance criteria or sub-tasks, or is a hard dependency or project rule (`CLAUDE.md`, the project's standards) for one that does.
- Re-fetch the ticket and read the spec's "Source trace" table (older specs: "Ticket trace"); without one, build the mapping yourself. A spec with no ticket is its own scope.
- Extras (`{beyond}` tasks, "Beyond the ticket", unrequested hardening, another ticket's work) are skipped and listed as "outside the ticket".
- Where a sub-task or comment contradicts the ticket's scope lines, the scope lines win. Where the spec and ticket disagree, the ticket's criteria win; record it.
- Never widen a task or add a mechanism the project already has. A problem outside the ticket is a finding, not a code change. Removing unrequested code is allowed only when the spec says it was dropped.

## 3. Work loop (until no feasible task remains)

1. **Dispatch plan:** use each task's owner tag in `tasks.md` (`[backend]` is `backend-engineer`, `[frontend]` is `frontend-ui-engineer`, `[qa]` is `qa-engineer`, `[docs]` stays with the main session) and its review marks (`{review: db}` adds `database-engineer`, `{review: security}` adds `security-engineer`). Without tags, decide the owner from the files each task names. Also mark for `database-engineer` any model, index, migration or data-script task, and for `security-engineer` any task touching authentication, sessions, authorization, payments, children's or personal data, secrets or dependencies. Group tasks into waves by dependency. A task with no clear owner goes to the closest agent by file paths.
2. **Show progress in the statusline.** The user's statusline (`~/.claude/statusline.ps1`) reads the spec's `tasks.md` for the checked-out branch and shows a count line (`done/total (pct%)`, plus `| N working`) from the task lines: `- [x] n.n` done, `- [~] n.n` in progress, `- [ ] n.n` open. So the moment you dispatch a task, change its line from `[ ]` to `[~]`; when it is accepted, change it to `[x]` (step 5); if it is parked, blocked or reverted, put it back to `[ ]`. Save `tasks.md` each time, so the count moves while the run works. No `[~]` may remain when the run ends.
3. **Run a wave:** brief each agent completely (spec folder, task text with its `(FR#, D#)` refs, files it may and may not touch, the decisions already taken, contract or earlier results, verification command, standing rules: follow `CLAUDE.md`, no commit, no push, no spec edits, no questions, tests for every new behaviour). Backend before frontend when an API contract is involved: take the contract (paths, shapes, error codes) from the backend agent's report and give it to the frontend agent. Read-only agents can run in parallel with anything; editing agents run in parallel only on disjoint files. For a fix, the agent writes the test first, sees it fail for the right reason, makes it pass, and temporarily breaks the production change to confirm the test fails, then restores it.
4. **Verify, do not trust:** read each agent's diff, confirm only its owned files changed, and re-run the task's verification command yourself. A required test, API, service or migration change that the task implies but did not name is part of the task.
5. **On success, commit and push this one task before anything else:** tick it in `tasks.md` (`[~]` to `[x]`) with a one-line note on any deviation, run the repo's lint and type checks on what changed and update the report. Commit that task's files with its tick and the report update (never secrets, local env files or unrelated changes), in the project's message format (ticket key), with a subject naming what the task delivers, no tool names or bylines. If the pre-commit hook fails, fix the cause and commit again. Then run `git push -u origin <branch>` (that exact form, every time) and check that it succeeded. One task, one commit, one push: never batch several tasks or a whole wave, even when agents ran in parallel. Fixes from the review gate and final validation are committed and pushed the same way. Only `--no-push` skips the push. If a push is rejected, do not rebase or force: keep committing locally and say so.
6. Start the next wave immediately.

Long commands run in the background and are waited on, not polled in a tight loop. The report file holds the state (done, in progress, next, decision log), so that after a context summary you re-read it and continue.

**Data changes (migrations, backfills):** `backend-engineer` writes them. Scripts are dry-run by default (an explicit flag to write), idempotent, batched, resumable, and print only counts and identifiers. Run them only against a local or throwaway database, never a non-local connection string. `database-engineer` reviews the migration and any data script (lock risk, order, indexes, reversibility) before the task is accepted. Write the before and after verification queries (counts only) and the rollback procedure.

## 3b. Error recovery

A failing command, test, build or implementation is work to do, not a stopping point.

1. Read the logs and stack trace, then the source involved. State the root cause before changing anything.
2. Re-dispatch the owning agent with the output and the diagnosis. Fix the cause; no temporary workaround, skipped test, loosened assertion or swallowed error.
3. After 3 attempts that do not work, **change the approach** rather than repeat it: diagnose it yourself from scratch, split the task, read the library's current documentation, or choose a different design that still meets the requirement.
4. Still failing: park it, finish the other tasks, then return to it at the end with what has been learned since.
5. Only when the approaches are exhausted: restore that task's files to the last commit (never other work), keep the tree green, and record "attempted, failed", every approach tried and the reason.

Stop repeating any action that keeps giving the same result. A flaky or environment failure is proven (by re-running or by the baseline) before it is called one.

## 4. Review gate (after the last feasible task)

Per repo, in parallel and read-only on the full branch diff: `code-reviewer` always; `security-engineer` when any task touched authentication, sessions, authorization, payments, children's or personal data, secrets, CORS, headers or dependencies; `database-engineer` when models, indexes, migrations or queries changed.

Send every Critical, High, blocker and important finding back to the owning agent with the finding quoted, re-run the affected verification and the same reviewer, and repeat while each round makes progress. A Critical or High finding that the approaches in section 3b cannot fix means **the task that caused it is reverted** and unticked, with the finding recorded. Fix lower findings when they are cheap and in scope; list the rest. A live secret anywhere in the diff is never committed or pushed: remove it, put it first in the report and tell the user to rotate it; if it is already in a commit, stop pushing and say so, and carry on locally.

## 5. Final validation and completion check

1. **Run everything** the project defines: the full unit and integration suites, the spec's end-to-end and API checks (`qa-engineer` writes and runs them; it reports bugs and does not fix product code), lint, type check, build, and migration up (and down where supported) on a throwaway database. Route each real bug to its owner and re-run. Re-run the fast regression commands yourself and compare with the agent's counts. Compare every failure with the baseline.
2. **Walk the ledger.** For every requirement and acceptance criterion, find the code that does it and the test or recorded run that proves it, frontend and backend both. A tick is not proof. Give each one verdict: **Verified**, **Built, not verified** (say what could not run), **Not built**, or **Outside the ticket**.
3. **Close the gaps.** Anything not Verified that you can still move forward goes back to section 3 as a new task. Repeat sections 3 to 5 until a full pass of the ledger finds nothing more you can do.
4. **No open lines.** Before reporting, count `- [ ]` and `- [~]` in `tasks.md`. Each one left is either done now (go back to section 3) or has a note under it naming what outside the run prevents it. Passing with a fake or a stand-in does not count while the real environment is approved and reachable.
5. **Status.** Only then update the spec README and Definition of Done to what is true. "Complete" requires every in-scope requirement Verified. Otherwise write "Implemented, <n> items blocked" and name them. Never tick or claim anything that is partial, untested or only checked with a fake where the requirement needs the real service.

## 6. Report (kept from the start, final version even if the run fails midway)

`<spec folder>/<spec-slug>-autonomous-<YYYY-MM-DD>.md`, updated after every task. The last message is its short version. It must let the user decide in two minutes:
1. **Result in one sentence**, the branch, the commit hashes, and the PR link if one was opened.
2. **Requirement ledger** with verdicts and evidence.
3. **Done and remaining:** tasks ticked, counts (done / total, done / feasible), agent per task.
4. **Blocked or not done, and why:** for each, what was tried and exactly what would unblock it.
5. **Review findings:** what each reviewer found and how it was resolved or why it is open.
6. **Test results:** commands, pass and fail counts, pre-existing failures, date and time, which counts you re-ran yourself.
7. **Decision log:** every open question and default, why, and the alternative, marked as needing confirmation.
8. **Known limitations and what needs your attention:** only what nobody but the user can do or know, most important first; a live secret goes first of all. Statements, never questions.
9. **Ready to run:** what was not done because a flag was off or a push was rejected, with the exact commands, the branch (created or reused) and the PR reviewer decision.
10. **Suggested next steps**, three at most.

## 7. Wrap-up

1. Commit the final spec status and report in one last commit, then push (unless `--no-push`).
2. `git status` must be clean apart from files you deliberately left out; name any.
3. Only after the last push succeeded: with `--pr`, open or reuse the PR (reviewer per section 0) with a short summary, what is not included, and dated test results. With `--jira`, post the comment, re-read it to confirm, retry once, else put its full text in the report.
4. Stop anything you started and remove or list the throwaway resources.

## Writing rules for everything this run produces
- Plain language; no tool names, "generated by" bylines or Claude signature in commits, PRs or comments.
- Never write "(no owner named)", "no owner named" or "owner not named"; state the need and who it concerns.
- No secrets, tokens or personal data in code, docs, commits or the report.
- Honest gaps: "built but not run", "not checked" and "skipped" are stated as such, never rounded up to done.
