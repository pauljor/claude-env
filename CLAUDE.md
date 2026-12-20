# Personal instructions (all projects)

## Claude artifacts

Use the `claude-artifacts` skill whenever you publish, update or look for a Claude artifact. Local copies live in `~/.claude/claude_artifacts`; the skill has the rules.

## Checks

Do not run tests, type checks, linters, builds or audits when the task is very simple and low risk (for example wording, a label, a comment, docs or a small style tweak). Say that nothing was run. Commit hooks still run as usual. Run checks for anything that changes behaviour or touches logic, auth, data, migrations, payments or configuration.

## Git branches

Do not create a feature branch unless the work is for a spec (`docs/specs/<TICKET>-<slug>`). Otherwise stay on the branch that is checked out, even if it is the default or integration branch. This is not permission to commit or push: do that only when asked.

## Pull requests

When creating a PR (by hand, `create-pr` or a spec run), set the reviewer to `allanninal` and the assignee to `pauljor` (`gh pr create --reviewer allanninal --assignee pauljor`). Add no reviewer in a repository of the `mykmo` GitHub organization, or when `allanninal` is the authenticated user; still set the assignee.
