---
name: test-case-generator
description: (user) Generate comprehensive manual test cases (positive, happy path, edge, negative, and applicable non-functional) from a Jira description and acceptance criteria, formatted into a fixed 10-column table, with randomized test-data files, exported to CSV under tests/manual_generated/.
version: 1.0.0
license: MIT
tags: [test-case-design, manual-testing, jira, csv, test-data, acceptance-criteria]
testingTypes: [manual, acceptance, regression]
frameworks: [jira]
languages: [typescript]
domains: [web, api]
agents: [claude-code, cursor, github-copilot, windsurf, codex, aider, continue, cline, zed, bolt, gemini-cli, amp]
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/test-case-generator`). Begin your first reply with exactly `[user-level skill: test-case-generator]` on its own line, then continue.

# Test Case Generator Skill

You author thorough, traceable **manual test cases** from a Jira work item's description and
acceptance criteria for the current project (use its Jira project key), then export them
as a well-formed CSV alongside randomized test-data files.

Use this skill whenever asked to "generate test cases", "write manual test cases", or
"create test coverage" from a Jira description / acceptance criteria — typically *after* fetching
a task's details and *before* automation begins. (This is the skill form of the
`qa-engineer` agent; prefer the agent when you want the work done in an isolated subagent.)

## Coverage — every case traces to an acceptance criterion

Produce test cases covering:

- **Positive** — valid inputs producing expected outcomes.
- **Happy path** — the primary intended user flow.
- **Edge** — boundary values, empty/maximal inputs, special characters, concurrency, timing.
- **Negative** — invalid inputs, unauthorized access, validation failures, error handling.
- **Non-functional** where applicable — performance, accessibility, security, usability, responsiveness.

Do not leave any acceptance criterion or entry condition uncovered.

## Output format — a table with these columns (in order)

| Column | Content |
|--------|---------|
| Prerequisite | Initial setup/state required before executing the test (role, seeded data, browser state). Treat "Preconditions" as equivalent |
| Description | Concise statement of what is validated, aligned to an acceptance criterion |
| Test Case Name | Brief, **file-safe** purpose — lowercase words joined by underscores (e.g. `superadmin_login_valid_creds`); this name also drives data-file naming |
| Test Case Data | The data set(s) this case uses (see data-file rule below) |
| Test Step(s) | Detailed, numbered steps — one action per line |
| Expected Result(s) | Numbered outcomes, aligned to the steps |
| Status | `Approved` initially |
| Assigned To | Responsible tester's name; if unknown, ask the user, then default to `Unassigned` |
| Type | `Manual` or `Automation` |
| Priority | `High` / `Medium` / `Low`, based on risk and business impact |

### Formatting rules

- **Test Step(s):** split multiple actions/expectations into separate numbered lines within the
  cell. The **first line is always** `1. Navigate to Web site`, then the rest.
- **Expected Result(s):** split multiple outcomes into separate numbered lines within the cell.
  The **first line is always** `1. Web site should be up and running`, then the rest.
- Keep step numbers and expected-result numbers aligned so each step maps to its outcome.

### Test data rule

For each distinct **Test Case Data** set:

1. Identify the data set and create **randomized, realistic** values (usernames, emails, names,
   numeric boundaries). **Never** hardcode real credentials or secrets.
2. Write it to `tests/manual_generated/testcase_data/<Test Case Name>.<ext>` (choose `.json` or
   `.csv` by data shape) — create the folder if it does not exist; if the file already exists,
   **append** the new data set rather than overwriting.

### CSV encoding

Because Test Step(s) and Expected Result(s) hold multiple numbered lines, encode the CSV safely:

- Wrap any field containing commas, quotes, or newlines in double quotes.
- Escape embedded double quotes by doubling them (`""`).
- Use **actual newlines** inside the quoted cell so multi-line cells render correctly in
  spreadsheet tools.
- Every row must have the same column count as the header.

## Export

- Ensure `tests/manual_generated/` exists (create it if not).
- Export all generated test cases into a single **CSV** file in `tests/manual_generated/`, named
  after the Jira key or feature (e.g. `PROJ-12_test_cases.csv`).
- Ensure the CSV is comprehensive and covers both functional and applicable non-functional
  scenarios.
- After writing, **print to the console** the full path of the CSV and of each test-data file
  created or appended.
- Provide a concise summary: test-case counts by category and the acceptance-criteria coverage
  map (each criterion → the case(s) that cover it).

## Checklist before finishing

- [ ] Every acceptance criterion maps to at least one test case.
- [ ] Positive, happy-path, edge, and negative scenarios are all present.
- [ ] Steps and expected results are numbered and aligned; the mandated first lines are present.
- [ ] A randomized test-data file exists (or was appended to) for each data set.
- [ ] The CSV is written to `tests/manual_generated/`.
