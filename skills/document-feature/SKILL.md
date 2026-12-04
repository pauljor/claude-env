---
name: document-feature
description: (user) Generate developer documentation (technical spec, API details, implementation notes) and a user-friendly how-to guide for a feature from its code. Use when asked to document a feature, write a how-to, or produce dev and user docs.
argument-hint: <feature name>
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/document-feature`). Begin your first reply with exactly `[user-level skill: document-feature]` on its own line, then continue.

Generate both developer documentation and a user guide for the feature: $ARGUMENTS

1. **Find the feature.** Scan the relevant code (routes, services, models, components, tests) and the project `CLAUDE.md`. Detect whether it is frontend, backend or full-stack and adjust the content.
2. **Follow the project's documentation patterns.** Look at the existing `docs/` folders and match their names, tone and structure. If the project has no convention, use `docs/dev/<feature>-implementation.md` and `docs/user/how-to-<action>.md`.
3. **Developer doc:** purpose, architecture and data flow, files involved (`path:line`), API contract (endpoints, auth, request and response, status codes, errors), data model and migrations, configuration, edge cases, how it is tested, and known limits.
4. **User doc:** a short step-by-step guide in plain language, with placeholders for screenshots (`[Screenshot: <what it shows>]`), expected results and common problems.
5. **Cross-link** the two docs and auto-link related existing documentation. Name both files after the feature or function.
6. Never include secrets, tokens, internal hosts or personal data. Only document what the code does; mark anything you could not confirm as not verified.
7. Report the files written. Do not commit unless asked.
