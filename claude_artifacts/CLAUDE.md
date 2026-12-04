# CLAUDE.md

This folder holds the local copy of every Claude artifact published from any project.

## Conventions

- One file per artifact: a short lowercase, hyphenated name ending in `.html` (for example `home-prep-app-flow.html`). Keep the name the same across republishes.
- `deployed-urls.txt` has one line per artifact in the form `file name | artifact URL`. Add a line after a first publish; update the line when the same file is republished.
- To update a published artifact, publish the same file path (or pass its URL) so the link stays the same. Do not publish a changed copy under a new name unless a separate artifact is wanted.
- The source of truth for a page that comes from a project is that project's own file (for example a spec folder); the file here is the publish copy. Say which project it came from in `deployed-urls.txt` if that is not obvious from the name.
- Artifacts are private until the owner shares them from the page's Share menu. Do not put secrets, keys, passwords or personal data in a page.

## Current artifacts

- `home-prep-app-flow.html`: how the homeschool app works (homeschool-frontend-prototype spec).
- `server-management-workflow.html`: how server management works in CloudSpry (FREETIER-455); source is `docs/specs/FREETIER-455-server-management/server-management-how-it-works.html` in the cloudspry-mvp repository.
