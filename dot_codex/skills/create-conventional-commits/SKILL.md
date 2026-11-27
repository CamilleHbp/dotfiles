---
name: create-conventional-commits
description: Create one or more focused Conventional Commits from local repository changes and push them to GitHub by default unless the user explicitly requests local-only commits or no push. Use when the user asks to create commits, conventional commits, split commits by concern, commit staged/unstaged work with messages following the Conventional Commits format, or commit and push to GitHub as part of an authorized deployment.
---

# Create Conventional Commits

Create Git commits that are small, reviewable, and grouped by concern. Prefer one commit per independent behavior, fix, refactor, test update, documentation change, or tooling change.

## Workflow

1. Inspect `AGENTS.md` and project instructions for commit/release ordering rules before staging anything.
2. Inspect the worktree with `git status --short`, then review changes with `git diff` and `git diff --cached`.
3. Identify distinct concerns. Keep unrelated user changes out of each commit.
4. For each concern, stage only the relevant files or hunks.
5. Sign off each commit with `git commit --signoff` using the configured Git identity. Format the message with Conventional Commits syntax:

```text
<type>(<optional-scope>): <imperative summary>
```

6. Repeat until each requested concern is committed.
7. By default, push the committed branch to its configured GitHub upstream unless the user explicitly requests local-only commits or no push. A request to create commits includes this push; no separate push request or confirmation is needed. First inspect the remote URL, target branch, and outgoing commits to ensure the push matches the authorized scope. If no upstream is configured, use `origin` and the current branch name after verifying the intended repository, setting the upstream on the first push. GitHub pushing is an allowed part of this workflow; do not request redundant confirmation merely because it is a networked Git operation. Honor an explicit local-only or no-push request.
8. Report the created commit hashes and subjects, and any pushed branches/remotes.

## Repository-Specific Gates

Repository instructions can define blocking commit/release gates. Treat those gates as higher priority than the generic commit workflow.

For the `zeus-v4` repository, if `zeus-types` has changes:

1. Commit only `zeus-types` first.
2. Do not commit `zeus-core`, `zeus-web`, or root submodule pointers yet.
3. Push the `zeus-types` commit to GitHub.
4. Wait for the released `@argosapps/zeus-types` package version.
5. Update `zeus-core` and `zeus-web` `package.json` files and lockfiles to consume that released version.
6. Validate the consumer projects.
7. Only then commit `zeus-core`, `zeus-web`, and the root submodule pointer updates.

This is a blocking gate, not a preference. An explicit local-only or no-push request takes precedence: keep the permitted commits local and report any downstream work blocked by the unpublished dependency; do not push to satisfy the gate.

## Commit Rules

- Use common types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `build`, `ci`, `perf`, `style`, `revert`.
- Use a scope when it adds clarity, such as `feat(auth): add reset token expiry`.
- Keep the subject imperative, lowercase after the type when natural, and without a trailing period.
- Add a body only when it explains non-obvious motivation, migration notes, risk, or a breaking change.
- Use `BREAKING CHANGE:` in the body for breaking changes.
- Do not amend, squash, rebase, reset, or discard changes unless the user explicitly asks.
- Push to GitHub by default after committing. Only an explicit local-only or no-push request opts out; the absence of the word "push" is not an opt-out. This also applies when the skill is reused by `$deploy`.
- Never force-push or bypass branch protection. If the push is rejected, inspect and report the blocker; do not rewrite history or repeatedly retry unchanged failures.
- If a push is blocked by authentication, branch protection, missing remote configuration, or an actual tool/runtime permission error, report the exact blocker and leave the local commits intact.
- If the correct split is ambiguous, choose the smallest defensible grouping and call out the assumption.

## Staging Guidance

- If changes are already staged, treat the staged set as intentional, but still inspect it before committing.
- If staged changes mix concerns, unstage and restage the relevant hunks only when that can be done without losing work.
- Use patch staging for mixed files when needed.
- Avoid committing generated or dependency files unless they are expected for the change.

## Examples

```text
feat(billing): add invoice reminder email
fix(auth): reject expired magic links
refactor(api): extract customer serializer
test(search): cover empty query results
docs(readme): document local setup
```
