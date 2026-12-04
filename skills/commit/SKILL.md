---
name: commit
description: (user) Stage all changes in the current repo, write a conventional commit message from the real diff, and commit. Never pushes. Use when asked to commit, save the work, or "commit this".
argument-hint: "[optional hint, e.g. \"type: fix\" or a ticket key]"
disable-model-invocation: true
---

<!-- scope-indicator -->
**Scope indicator:** this skill is installed at user level (`~/.claude/skills/commit`). Begin your first reply with exactly `[user-level skill: commit]` on its own line, then continue.

Stage all changes, write a commit message from them, and commit. Hint from the user (may be empty): $ARGUMENTS

**Never run `git push`, never open a PR, never force anything.** The user pushes. Stop after the commit and say so.

## Steps

1. **Work in the right repo.** Several projects here are separate git repos: run git from the repo that holds the changes (`git rev-parse --show-toplevel`), never from a parent workspace folder. Stage with `git add -A` from that root.
2. **Look at what is staged** (in parallel): `git status --short`, `git diff --cached --stat` and `git diff --cached` (read the real diff, do not guess from file names), `git log -10 --format=%s` to match the repo's style, `git branch --show-current`.
3. **Stop and ask** (unstage with `git restore --staged <path>`) instead of committing if:
   - the branch is the default or a protected one (`main`, `master`, `develop`, `staging`, or what `CLAUDE.md` names): offer to create a feature branch;
   - nothing is staged;
   - the diff contains something that must not be committed: `.env` files, tokens, keys, credentials, database dumps, scratch files, `node_modules`, build output, temporary scripts. Name the files and ask.
4. **Write the message** in the repo's style (conventional commits unless the log shows otherwise; lower case, no trailing period):
   - Subject: `<type>(<optional scope>): <what changed>`, 72 characters or fewer, imperative. Types: `feat`, `fix`, `chore`, `test`, `docs`, `refactor`, `perf`, `style`, `build`, `ci`. Pick by the diff: new behaviour is `feat`, a bug fix is `fix`, docs or specs only is `docs` or `chore`.
   - If the repo prefixes messages with a ticket key (for example `PROJ-33:`), follow that; take the key from the hint, the branch name or the specs.
   - Body only when the why is not obvious: a blank line, then 2 to 6 short lines on what changed and why, not a file list. Mention migrations, new endpoints, behaviour changes and anything a reviewer must know.
   - Describe the whole staged diff, not only the last thing done in the conversation.
   - **No trailers or signature** unless the project's attribution settings require them: no `Co-Authored-By`, no "Generated with" line.
5. **Commit without asking** using a HEREDOC so formatting survives:
   ```bash
   git commit -m "$(cat <<'EOF'
   feat(scope): ...

   - ...
   EOF
   )"
   ```
   Never use `--no-verify`, `--amend` or `--no-gpg-sign`. If a hook fails, fix the cause, stage again and make a **new** commit.
6. **Final reply:** run `git log -1 --stat` and `git log -1 --format=%B`, then start the reply with the heading `Commit message` and the stored message in a fenced block, exactly as committed. Below it: the short hash, the branch, and the files changed. End with: `Not pushed. Push when ready with: git push` (use `git push -u origin <branch>` when there is no upstream yet).

## Rules

- Do not run the test suite from this skill unless asked.
- Keep the subject honest: a redesign is "redesign"; a styling-only change is not `feat`.
