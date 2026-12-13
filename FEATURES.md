# Claude features (generic, shared by all projects)

Hand-maintained and installed at user level (`~/.claude`): available in every project and folder. Each skill reads the current project's `CLAUDE.md` for its Jira site, project key, test commands, statuses and conventions, so nothing here is tied to one repo. Anything specific to a single repo stays in that repo's own `.claude/`.

## Skills (type `/name`)
| Skill | Purpose | Auto-invoked? |
|---|---|---|
| `spec-plan` | Kiro-style requirements, design, tasks, README; stops for approval | yes |
| `implement-spec-auto` | Fully autonomous implementation of a spec through the specialist agents: never asks, resolves open questions itself and logs them, recovers from failures, loops until every requirement is verified or proven blocked; creates the feature branch if missing, review gate (code, security, database), commits and pushes after every task, keeps a report; `--pr` and `--jira` opt in (PR reviewer `allanninal` except in the mykmo org), `--no-push` stays local, `--solo` skips delegation | no (you type it) |
| `create-odoo-ticket` | Create an Odoo ticket (project task) from a spec folder, PR or text through the project's Odoo helper: finds the project and stage by name, assigns it, writes an HTML description from the real spec and status, optional sub-tasks, `--dry-run` shows the payload first, reads the ticket back; stops on a rejected API key and never prints it | yes |
| `create-pr` | Open a PR for the current branch: checks the branch holds only what belongs (no .env, secrets or stray files), runs the project's checks, pushes the feature branch, and creates the PR with a specific title and a description built from the real diff, spec and test results (what was not run is stated); never merges, force-pushes or signs it | yes |
| `review-pr` | Review a pull request against the project's rules and the spec: whole-change check first, then code, security, data, API, frontend and tests, with evidence; writes a verdict, must-fix items, suggestions, what is good and missing tests; posts only with `--post` and never approves or merges | yes |
| `resolve-pr-suggestions` | Read a PR reviewer's review, fix the suggested items (must-fix only when asked), say what was not changed and why, check the work, then after commit and push post one PR comment that lists each item's outcome and mentions the reviewer; never merges or resolves threads | yes |
| `commit` | Stage, write a conventional message, commit, never push | no (you type it) |
| `report-bugs` | Jira bugs from failed test runs, assigned to you at creation, with proposed fix, links and a dedupe log | no |
| `jira-comment` | One skill for every Jira comment, one format: bold status line, Done / In progress / To do / Blockers, Not covered, closing "For the team" line; always stakeholder-readable, verified facts, no duplicates, rewrite in place (`--rewrite`), check before posting | no (you type it) |
| `ticket-alignment` | Check a Jira ticket against the implementation, comment verdicts | no |
| `sync-ticket-status` | Review a Jira ticket against its spec, run report and linked bugs, then propose and apply parent and sub-task statuses (spec done + clean run = Review, bugs already in Review do not block; sub-tasks first, gated, never Done on its own), verify, fix status wording in own comments | yes |
| `spec-done-check` | List a spec's done items with code evidence, leaving manual and automated testing out; does not trust ticks, runs no tests, changes nothing | yes |
| `document-feature` | Developer doc plus user how-to for a feature | yes |
| `automate-ticket` | Jira ticket -> automated tests per project conventions | no |
| `draft-test-steps` | One happy-path manual case posted as a Jira comment | no |
| `test-case-generator` | Manual test cases and CSV from acceptance criteria | yes |
| `unit-test-generation` | High-signal unit tests for existing code | yes |
| `playwright-e2e` | Playwright end-to-end tests (setup and teardown rules included) | yes |
| `pr-test-coverage-review` | Map a PR diff to the tests it needs | yes |
| `jira-qa-workflows` | Bug lifecycle, JQL, QA dashboards and rituals | yes |
| `progress-report` | Plain-language HTML progress dashboard for any project (done / in progress / to do / blocked, key accomplishments, status-board diagram, next steps, team attention), checked against specs, run reports, bug logs, git and optionally Jira; `--md` adds a markdown twin | yes |
| `html-report` | Self-contained HTML report with diagrams, tiles and badges from a markdown report; used by `progress-report` as the companion page | yes |
| `zephyr-test-generator` | Mirror a test into Zephyr Scale | yes |
| `deepeval-llm-evaluation` | Test LLM apps with DeepEval | yes |

## Agents
Six user-level agents. They replace the earlier `backend-reader`, `fastapi-expert`, `pydantic-validator-expert`, `mongodb-beanie-specialist`, `test-case-author` and `test-reviewer`, whose jobs were merged into them (listed in each agent's "merged from" sections).

Full-stack team (all Sonnet, each with its own file ownership; they follow the project's `CLAUDE.md`, never commit or push, and end with a report of findings, changes, test results and open items):

| Agent | Role | Tools | Owns |
|---|---|---|---|
| `frontend-ui-engineer` | React/TypeScript frontend developer and UI/UX designer; proposes a design first when requirements are unclear | Read, Write, Edit, Bash, Grep, Glob | Frontend source and its component tests |
| `backend-engineer` | FastAPI/Python endpoints, auth, business rules, integrations; also Pydantic validators, MongoDB/Beanie code and read-only endpoint lookups | Read, Write, Edit, Bash, Grep, Glob | Backend code, migration files, backend tests |
| `database-engineer` | Database administrator for PostgreSQL and MongoDB: health, permissions, indexes, query performance, backups, schema and model review, integrity; never runs destructive or write statements | Read, Grep, Glob, Bash (read-only use) | Nothing (recommends only) |
| `qa-engineer` | Playwright and API tests, regression, coverage, bug reports, manual test cases and CSV from Jira; does not fix product code | Read, Write, Edit, Bash, Grep, Glob, Skill | E2E and API suites, fixtures |
| `code-reviewer` | Read-only review for quality, security, performance, architecture, and of automated tests against project conventions | Read, Grep, Glob, Bash (read-only use) | Nothing (reports only) |
| `security-engineer` | Application and data security: threat modelling, auth, sessions, authorization, payments, children's data, dependencies, secrets and configuration; reports risks with evidence, never attacks shared or production systems | Read, Grep, Glob, Bash (read-only use) | Nothing (reports only) |

Run read-only investigations (`database-engineer`, `code-reviewer`, `security-engineer`, `backend-engineer` in lookup mode) in parallel; run the editing agents in parallel only on separate files. Agents cannot call each other, so the main session sequences them: backend, then frontend, then review, then QA.

## Settings and hooks
`settings.json` (merged into `~/.claude/settings.json`) pre-approves safe test, lint and read-only git commands and denies reading `.env` files, force pushes and `down -v`. `hooks/block_secrets.py` (PreToolUse on Write and Edit) blocks writes to `.env` files and content holding a JWT, private key, AWS key or a literal password or secret in config files. The MCP servers `context7` and `sequential-thinking` are registered at user scope (`claude mcp list`).

## Not here on purpose
The built-in `/code-review` and `/security-review` replace the old per-repo review and audit commands. Repo-specific workflows (Zephyr/Google Sheet sync, MathMatters domain agents, Hoppscotch collection tooling) remain in their own repos.

## Scope indicator
Every user-level skill starts its first reply with `[user-level skill: <name>]`, and every user-level agent starts its final report with `[user-level agent: <name>]`. A skill, command or agent that shows no such tag comes from the current project (or a plugin). To change the wording, edit the `scope-indicator` line in each file.
