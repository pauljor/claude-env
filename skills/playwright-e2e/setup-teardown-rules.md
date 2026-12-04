# Playwright Setup/Teardown Rules for Claude Code Agent

## Core Principle
**Every Playwright test MUST have explicit setup and teardown logic.** Tests without proper initialization and cleanup are considered incomplete and MUST be refused.

---

## Rule 1: Browser & Page Lifecycle Management

### Why It Matters
- Browser instances leak memory if not properly closed
- Shared state between tests causes flaky, unreliable tests
- Isolated browser contexts prevent cross-test contamination

### Mandatory Pattern (TypeScript)
```typescript
// ✅ REQUIRED: Use beforeEach/afterEach for browser lifecycle
beforeEach(async () => {
  browser = await chromium.launch();
  context = await browser.newContext();
  page = await context.newPage();
});

afterEach(async () => {
  if (page) await page.close();
  if (context) await context.close();
  if (browser) await browser.close();
});
```

### Refusal Criteria
- ❌ Tests that create a single shared `page` across multiple test cases
- ❌ Missing `browser.close()` or `page.close()` statements
- ❌ No beforeEach/afterEach hooks (or equivalent using Playwright fixtures)
- ❌ Browser/page instances created at module level without per-test isolation

---

## Rule 2: Database & API Fixture Setup

### Why It Matters
- Tests must run against known, deterministic state
- Leftover data from one test corrupts subsequent tests
- Rollback/cleanup prevents cascading failures

### Mandatory Patterns (TypeScript)

#### Option A: Database Cleanup (Recommended for most projects)
```typescript
beforeEach(async () => {
  // Reset database to clean state
  await db.reset(); // or truncate tables
  // OR use transactions that rollback
  await db.transaction(() => {
    // test runs in a transaction
  });
});

afterEach(async () => {
  // Explicit cleanup of any created records
  await db.clean();
});
```

#### Option B: API Fixture Seeding
```typescript
beforeEach(async () => {
  // Create known test data via API
  testUser = await api.createUser({ 
    email: `test-${Date.now()}@example.com` 
  });
  testProject = await api.createProject({ owner: testUser.id });
});

afterEach(async () => {
  // Clean up created resources
  if (testUser?.id) await api.deleteUser(testUser.id);
  if (testProject?.id) await api.deleteProject(testProject.id);
});
```

### Refusal Criteria
- ❌ Tests that depend on data from previous test runs
- ❌ Hardcoded IDs or email addresses shared across tests
- ❌ No database/API reset between test cases
- ❌ Queries against production or shared non-test databases
- ❌ Missing DELETE, TRUNCATE, or ROLLBACK in teardown

---

## Rule 3: Authentication & Session Management

### Why It Matters
- Leftover auth tokens/sessions cause test isolation failures
- Cross-test authentication state leads to false passes/failures
- Proper login/logout ensures each test starts with correct permissions

### Mandatory Pattern (TypeScript)
```typescript
beforeEach(async () => {
  page = await context.newPage();
  
  // Explicit login before each test
  await loginAs(page, testUser); // helper function
  // OR
  await page.goto('/login');
  await page.fill('[data-testid=email]', testUser.email);
  await page.fill('[data-testid=password]', testUser.password);
  await page.click('[data-testid=login-btn]');
  await page.waitForURL('/dashboard'); // verify login succeeded
});

afterEach(async () => {
  // Explicit logout
  await page.goto('/logout');
  // OR clear cookies/localStorage
  await context.clearCookies();
  await page.evaluate(() => localStorage.clear());
  
  await page.close();
  await context.close();
});
```

### Refusal Criteria
- ❌ Reusing a single authenticated session across multiple tests
- ❌ Logging in once at the module level for all tests
- ❌ Missing logout or cookie/token clearing
- ❌ No verification that login succeeded (`waitForURL`, element visibility checks)
- ❌ Tests that assume user is already logged in without explicit setup

---

## Rule 4: Network & API Mocking Setup

### Why It Matters
- Tests without mocking are flaky and slow
- External API calls make tests unreliable and environment-dependent
- Mocked responses ensure predictable, repeatable test behavior

### Mandatory Pattern (TypeScript)
```typescript
beforeEach(async () => {
  // Set up route interception BEFORE navigating
  await page.route('/api/**', route => {
    if (route.request().method() === 'GET' && route.request().url().includes('/users')) {
      route.abort('blockedbyclient'); // or fulfill with mock
    } else {
      route.continue();
    }
  });
  
  // OR use MSW (Mock Service Worker) with beforeEach hook
  server = setupServer(
    rest.get('/api/users', (req, res, ctx) => {
      return res(ctx.json({ users: mockUsers }));
    })
  );
  server.listen();
  
  await page.goto(TEST_URL);
});

afterEach(async () => {
  // Clear all route handlers
  await page.unroute('**/*');
  
  // OR cleanup MSW
  server.close();
});
```

### Refusal Criteria
- ❌ Network requests made to production or external APIs
- ❌ Missing route interception setup for API calls
- ❌ Mock responses set up inconsistently across tests
- ❌ No teardown of route/mock server handlers
- ❌ Hardcoded waits for external services (use mocks instead)

---

## Rule 5: Test Data & Environment Variables

### Why It Matters
- Hardcoded values make tests brittle and non-portable
- Environment-specific configuration must be isolated
- Cleanup of test-generated files/artifacts is essential

### Mandatory Pattern (TypeScript)
```typescript
beforeEach(async () => {
  // Load test config from env or fixtures
  const testEnv = {
    baseUrl: process.env.TEST_BASE_URL || 'http://localhost:3000',
    testEmail: `test-${Date.now()}@example.com`, // unique per test
    testPassword: process.env.TEST_PASSWORD,
  };
  
  // Create temporary test file/artifact if needed
  testArtifact = await createTempFile(`test-${uuid()}.json`);
});

afterEach(async () => {
  // Clean up temporary files
  if (testArtifact) await fs.unlink(testArtifact);
  
  // Clear env-specific state
  delete process.env.OVERRIDE_SETTING;
});
```

### Refusal Criteria
- ❌ Hardcoded email addresses, user IDs, or product names
- ❌ Missing environment variable documentation
- ❌ Test files/artifacts left behind after test completion
- ❌ No isolation of test-specific config from production config
- ❌ Reusing static test data that may be modified by previous tests

---

## Rule 6: Visual & Performance Cleanup

### Why It Matters
- Screenshots/videos from previous tests pollute the test output
- Performance metrics must be reset between tests
- Audit logs must be isolated per test

### Mandatory Pattern (TypeScript)
```typescript
beforeEach(async () => {
  // Clear performance metrics
  metrics = { navigationTime: 0, loadTime: 0, renderTime: 0 };
  
  // Set up screenshot/video capture directory
  screenshotDir = `./screenshots/test-${uuid()}`;
  await fs.mkdir(screenshotDir, { recursive: true });
});

afterEach(async () => {
  // Capture screenshot on failure only
  if (testInfo.status !== 'passed') {
    const screenshotPath = `${screenshotDir}/failure.png`;
    await page.screenshot({ path: screenshotPath });
  }
  
  // Assert performance metrics met targets
  expect(metrics.navigationTime).toBeLessThan(3000);
  
  // Clean up or archive test artifacts
  if (process.env.CLEANUP_SCREENSHOTS === 'true') {
    await fs.rm(screenshotDir, { recursive: true });
  }
});
```

### Refusal Criteria
- ❌ Screenshots/videos accumulated without cleanup
- ❌ Performance metrics not reset between tests
- ❌ No distinction between success and failure artifact capture
- ❌ Audit logs or console output not isolated per test

---

## Agent Enforcement Rules

### When to REFUSE test generation:
1. **No Setup**: Any test without `beforeEach` (or Playwright fixture equivalent)
2. **No Teardown**: Any test without `afterEach` 
3. **Incomplete Cleanup**: Browser/page/context not closed; DB not rolled back; auth not cleared
4. **Shared State**: Multiple tests reusing the same page, context, or database records
5. **Missing Isolation**: No unique test identifiers (timestamps, UUIDs) for test data
6. **Unverified Setup**: No assertions or checks that setup succeeded (e.g., login verification)

### Response Template (Refuse):
```
❌ CANNOT generate this test. Missing required setup/teardown:
   - [MISSING ITEM 1]
   - [MISSING ITEM 2]

REQUIRED before proceeding:
   ✓ beforeEach: Browser/page lifecycle initialization
   ✓ afterEach: Browser/page cleanup + browser.close()
   ✓ [Any missing from above list]

Please clarify the test scenario, and I will generate a complete, properly isolated test.
```

### Response Template (Accept with Setup/Teardown):
```
✅ Generating test with full setup/teardown:
   ✓ beforeEach: Browser/page init + [DB reset/Login/API mock]
   ✓ Test body: [Scenario]
   ✓ afterEach: [Page close + Context close + Browser close + Other cleanup]
```

---

## TypeScript Playwright Fixture Example (Modern Approach)

### Recommended: Use Playwright Test Fixtures
```typescript
import { test, expect } from '@playwright/test';

const testFixtures = test.extend<{ 
  authenticatedPage: Page;
  testUser: User;
}>({
  authenticatedPage: async ({ page }, use) => {
    // Setup
    const testUser = await api.createUser();
    await page.goto('http://localhost:3000/login');
    await loginAs(page, testUser);
    await page.waitForURL('/dashboard');
    
    // Provide to test
    await use(page);
    
    // Teardown
    await api.deleteUser(testUser.id);
    await page.close();
  },
  testUser: async ({}, use) => {
    const user = await api.createUser({
      email: `test-${Date.now()}@example.com`,
      role: 'admin'
    });
    await use(user);
    await api.deleteUser(user.id);
  }
});

// Use in tests:
testFixtures('should edit profile', async ({ authenticatedPage, testUser }) => {
  await authenticatedPage.click('[data-testid=edit-profile]');
  await authenticatedPage.fill('[data-testid=name]', 'New Name');
  await authenticatedPage.click('[data-testid=save]');
  await expect(authenticatedPage.locator('[data-testid=name]')).toContainText('New Name');
});
```

---

## Summary Checklist

For **every** generated test, verify:
- [ ] `beforeEach` initializes browser, context, page
- [ ] `beforeEach` resets/seeds database OR creates fresh API resources
- [ ] `beforeEach` performs explicit login with verification
- [ ] `beforeEach` mocks external API calls
- [ ] `beforeEach` creates unique test data (not hardcoded)
- [ ] Test body has clear arrange/act/assert
- [ ] `afterEach` logs out or clears auth tokens
- [ ] `afterEach` cleans up created resources (DB records, files)
- [ ] `afterEach` closes page, context, browser in correct order
- [ ] No shared state between tests
- [ ] No production/external dependencies

---

## References
- [Playwright Best Practices](https://playwright.dev/docs/best-practices)
- [Playwright Fixtures](https://playwright.dev/docs/test-fixtures)
- [Test Isolation](https://playwright.dev/docs/best-practices#test-isolation)
