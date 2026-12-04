---
name: zephyr-test-generator
description: (user) Mirror a generated Playwright test into Zephyr Scale Cloud — create or update a test case (with steps) in the feature-mapped domain folder, optionally record a Pass/Fail execution, and return the Zephyr case key + folder for write-back to Jira. Uses the Zephyr Scale Cloud REST v2 API.
whenToUse: After a Playwright spec has been generated/run for a Jira work item, to sync it into the Zephyr Scale case library. Invoked by the automate-ticket skill; also usable directly ("mirror this test into Zephyr", "create a Zephyr case for PROJ-12").
version: 2.0.0
license: MIT
tags: [zephyr, zephyr-scale, test-management, jira, rest-api, ci-reporting]
testingTypes: [reporting, acceptance, regression]
languages: [typescript]
domains: [web, api]
agents: [claude-code, cursor, github-copilot, windsurf, codex, aider, continue, cline, zed, bolt, gemini-cli, amp]
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/zephyr-test-generator`). Begin your first reply with exactly `[user-level skill: zephyr-test-generator]` on its own line, then continue.

# Zephyr Test Generator Skill

Mirror a generated Playwright test into the **Zephyr Scale Cloud** case library for the current
project: create or update a **test case** (with steps) in the correct folder,
optionally record an **execution** result, and return the **Zephyr case key + folder** so the
caller can append it to the Jira Description.

This targets **Zephyr Scale Cloud** (SmartBear), API base **`https://api.zephyrscale.smartbear.com/v2`**.
Do **not** use the Server/DC `/rest/atm/1.0` endpoints or Xray — this project is Zephyr Scale Cloud.

## Inputs (the caller provides these)

| Input | Example | Notes |
|-------|---------|-------|
| Test Name | `admin_search_for_class` | Drives the case title and dedupe |
| Task key | `PROJ-12` | Linked issue / fallback title |
| Description | Jira description text | Becomes the case **objective** |
| Steps | Jira Test Steps / spec `test.step()`s | Become Zephyr test steps |
| Feature / component | `login`, `billing`, or the Jira component | Mapped to a **domain folder** (routing below) |
| Result | `Pass` \| `Fail` | Optional — only when recording an execution |

**Feature → Zephyr domain-folder routing.** These are the project's existing top-level folders
(verified live). Route by the work item's feature, in precedence order:

1. The Jira **component**, if it names/contains a domain below.
2. Otherwise, keyword-match on the Jira **summary** / **Test Name**.
3. Otherwise, fall back to **`00 Waiting Room`** (triage) — never invent a new folder.

| Signal keywords (component / summary / Test Name) | Zephyr domain folder |
|---|---|
| login, sign-in/out, logout, auth, sso, auth0, mfa, session | `01 User Authentication` |
| account, profile, role, rbac, permission, credential, password, password reset, user management | `02 Account Management` |
| dashboard, resource visualization, widget, overview | `03 Dashboard & Resource Visualization` |
| billing, cost, invoice, payment, budget, spend | `04 Billing and Cost Management` |
| infrastructure, provisioning, resource management | `05 Infrastructure Management` |
| security analytics, threat, vulnerability, security group | `06 Security Analytics` |
| performance, optimization, latency, autoscaling | `07 Performance Optimization` |
| multi-account, organization, account switching | `08 Multi-Account Management` |
| advanced analytics, report, reporting, insights | `09 Advance Analytics & Reporting` |
| encryption, compliance, hardening, security feature | `10 Enhance Security Features` |
| aws, ec2, s3, rds, instance, storage, database, service integration | `11 AWS Service Integration` |
| *(no match)* | `00 Waiting Room` |

Match by exact name among **top-level** folders (`parentId == null`) and place the case there.
Do **not** create role folders (`AsAdmin`/`AsMember`/`AsSuper`) — those live under `00 Waiting
Room` and are not the target taxonomy.

## Output (return this to the caller)

`{ testCaseKey, folder }` — e.g. `{ "testCaseKey": "PROJ-T45", "folder": "01 User Authentication" }`.
The caller appends `Zephyr: PROJ-T45 (01 User Authentication)` to the Jira Description.

## Config

```bash
# From .env (never hardcode). ZEPHYR_TOKEN is a Zephyr Scale API token, NOT the Jira token.
ZEPHYR_BASE="https://api.zephyrscale.smartbear.com/v2"
ZEPHYR_PROJECT_KEY="<your Jira project key>"
# Authorization: Bearer $ZEPHYR_TOKEN   on every request
```

Sanity check the token/endpoint before doing real work:

```bash
curl -s -H "Authorization: Bearer $ZEPHYR_TOKEN" "$ZEPHYR_BASE/healthcheck"
```

## Procedure

1. **Resolve the folder id.** Map the feature to a domain folder using the routing table above.
   `GET /folders?projectKey=${ZEPHYR_PROJECT_KEY}&folderType=TEST_CASE&maxResults=100` (paginate via
   `startAt` until `isLast`; results under `values`). Find the **top-level** folder
   (`parentId == null`) whose `name` exactly equals the mapped domain (or `00 Waiting Room`) and
   use its `id`. These folders already exist — do not create new top-level folders.
2. **Dedupe.** `GET /testcases?projectKey=${ZEPHYR_PROJECT_KEY}&folderId=<id>` and look for a case whose `name`
   equals the Test Name. **Never create a duplicate** — if found, update it (step 4); else create
   (step 3).
3. **Create the case.**
   ```
   POST /testcases
   { "projectKey": "${ZEPHYR_PROJECT_KEY}", "name": "<Test Name>", "objective": "<Description>",
     "folderId": <id>, "statusName": "Approved", "priorityName": "Normal",
     "labels": ["AI Generated"] }
   ```
   Capture the returned `key` (e.g. `PROJ-T45`).
4. **Update an existing case** (dedupe hit): `PUT /testcases/{testCaseKey}` with the merged full
   body (Zephyr PUT replaces the resource — fetch with `GET /testcases/{key}` first, then apply the
   new `objective`/`labels`). Keep the same `key`.
5. **Write the steps.**
   ```
   POST /testcases/{testCaseKey}/teststeps
   { "mode": "OVERWRITE",
     "items": [ { "inline": { "description": "<step>", "testData": "", "expectedResult": "<expected>" } }, ... ] }
   ```
   Map each Jira Test Step / spec `test.step()` to one item; map each acceptance criterion /
   expected result into the matching `expectedResult`.
6. **(Optional) Record the execution** when a `Result` was passed. Cloud executions require a test
   cycle, so ensure/create one, then post the result:
   ```
   POST /testcycles      { "projectKey": "${ZEPHYR_PROJECT_KEY}", "name": "AI Automation <YYYY-MM-DD>" }   -> cycleKey
   POST /testexecutions  { "projectKey": "${ZEPHYR_PROJECT_KEY}", "testCaseKey": "<key>",
                           "testCycleKey": "<cycleKey>", "statusName": "Pass" | "Fail" }
   ```
7. **Return** `{ testCaseKey, folder }`.

## Reference — a typed helper (matches src/ TypeScript style)

```typescript
// Minimal Zephyr Scale Cloud v2 client. All calls send Authorization: Bearer $ZEPHYR_TOKEN.
const BASE = 'https://api.zephyrscale.smartbear.com/v2';
const PROJECT = process.env.ZEPHYR_PROJECT_KEY!;

async function zephyr(path: string, init: RequestInit = {}) {
  const res = await fetch(`${BASE}${path}`, {
    ...init,
    headers: {
      Authorization: `Bearer ${process.env.ZEPHYR_TOKEN}`,
      'Content-Type': 'application/json',
      ...(init.headers ?? {}),
    },
  });
  if (!res.ok) throw new Error(`Zephyr ${init.method ?? 'GET'} ${path} -> ${res.status} ${await res.text()}`);
  return res.status === 204 ? null : res.json();
}

// Feature → existing top-level domain folder (verified live). No match → triage.
const DOMAIN_ROUTES: [RegExp, string][] = [
  [/login|sign[- ]?in|sign[- ]?out|logout|auth0|\bsso\b|\bmfa\b|session|\bauth\b/i, '01 User Authentication'],
  [/account|profile|\brole\b|\brbac\b|permission|credential|password|user management/i, '02 Account Management'],
  [/dashboard|resource visualization|widget|overview/i, '03 Dashboard & Resource Visualization'],
  [/billing|\bcost\b|invoice|payment|budget|spend/i, '04 Billing and Cost Management'],
  [/infrastructure|provisioning|resource management/i, '05 Infrastructure Management'],
  [/security analytics|threat|vulnerability|security group/i, '06 Security Analytics'],
  [/performance|optimization|latency|autoscal/i, '07 Performance Optimization'],
  [/multi[- ]?account|organization|account switch/i, '08 Multi-Account Management'],
  [/advanced analytics|report|insight/i, '09 Advance Analytics & Reporting'],
  [/encryption|compliance|hardening|security feature/i, '10 Enhance Security Features'],
  [/\baws\b|\bec2\b|\bs3\b|\brds\b|instance|storage|database|service integration/i, '11 AWS Service Integration'],
];

function mapFeatureToFolder(signal: string): string {
  const s = signal.toLowerCase().replace(/[_-]+/g, ' '); // "admin_reset_password" -> "admin reset password"
  for (const [re, folder] of DOMAIN_ROUTES) if (re.test(s)) return folder;
  return '00 Waiting Room';
}

// Match an existing TOP-LEVEL folder by exact name; never create one.
async function resolveFolderId(domain: string): Promise<number> {
  let startAt = 0;
  for (;;) {
    const page = await zephyr(`/folders?projectKey=${PROJECT}&folderType=TEST_CASE&maxResults=100&startAt=${startAt}`);
    const hit = page.values.find((f: any) => f.parentId == null && f.name === domain);
    if (hit) return hit.id;
    if (page.isLast) break;
    startAt += page.values.length;
  }
  throw new Error(`Zephyr domain folder not found: ${domain}`);
}

type MirrorInput = {
  testName: string;
  description: string;
  feature: string;                // Jira component / summary / Test Name — routed to a domain folder
  steps: { description: string; expectedResult: string }[];
  result?: 'Pass' | 'Fail';
};

async function mirrorToZephyr(input: MirrorInput): Promise<{ testCaseKey: string; folder: string }> {
  const domain = mapFeatureToFolder(input.feature);
  const folderId = await resolveFolderId(domain);

  // Dedupe by name within the folder.
  const existing = await zephyr(`/testcases?projectKey=${PROJECT}&folderId=${folderId}&maxResults=100`);
  const match = existing.values.find((c: any) => c.name === input.testName);

  let testCaseKey: string;
  if (match) {
    testCaseKey = match.key;
    const full = await zephyr(`/testcases/${testCaseKey}`);
    await zephyr(`/testcases/${testCaseKey}`, {
      method: 'PUT',
      body: JSON.stringify({ ...full, objective: input.description, labels: ['AI Generated'] }),
    });
  } else {
    const created = await zephyr('/testcases', {
      method: 'POST',
      body: JSON.stringify({
        projectKey: PROJECT, name: input.testName, objective: input.description,
        folderId, statusName: 'Approved', priorityName: 'Normal', labels: ['AI Generated'],
      }),
    });
    testCaseKey = created.key;
  }

  await zephyr(`/testcases/${testCaseKey}/teststeps`, {
    method: 'POST',
    body: JSON.stringify({
      mode: 'OVERWRITE',
      items: input.steps.map((s) => ({ inline: { description: s.description, testData: '', expectedResult: s.expectedResult } })),
    }),
  });

  return { testCaseKey, folder: domain };
}
```

## Common mistakes

1. Hitting the Jira base URL / `/rest/atm/1.0` (Server/DC) instead of `api.zephyrscale.smartbear.com/v2` (Cloud).
2. Using the **Jira** API token instead of the **Zephyr Scale** token — they are different credentials.
3. Creating a duplicate case instead of deduping by name within the folder.
4. Posting a `/testexecutions` result without a `testCycleKey` (Cloud requires a cycle).
5. Writing steps with `mode: "APPEND"` on a re-sync, doubling the steps — use `OVERWRITE`.
6. Forgetting to return `{ testCaseKey, folder }`, so the caller can't write it back to Jira.
7. Creating parallel role folders (`AsAdmin`/…) instead of routing to the existing `NN <Domain>` folders; uncategorized cases go to `00 Waiting Room`.

## Checklist

- [ ] Token/endpoint verified via `GET /healthcheck`.
- [ ] Folder resolved (or created) for the routed role folder.
- [ ] Deduped by Test Name — updated in place if the case already existed.
- [ ] Steps written with `OVERWRITE`; each maps a Jira step → expected result.
- [ ] Execution recorded only when a Result was provided (with a test cycle).
- [ ] Returned `{ testCaseKey, folder }` to the caller.
