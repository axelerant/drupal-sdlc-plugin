---
name: pr-creator
description: "Create a pull request from completed work. Generates PR title, description, what changed, test plan, and risk level. Always run the validate skill before using this."
---

# PR Creator

Generate a complete pull request from finished work.

## Project Environment

Read `github_owner`, `github_repo`, and `jira_cloud_id` from the **Drupal SDLC Plugin Configuration** section of CLAUDE.md (auto-loaded every session). If missing, run `/drupal-sdlc:onboarding` first.

## Current Branch
```
!`git branch --show-current 2>/dev/null`
```

## Changed Files vs Main
```
!`git diff --name-only main 2>/dev/null || git diff --name-only HEAD~1`
```

## Diff Stats
```
!`git diff --stat main 2>/dev/null || git diff --stat HEAD~1`
```

## Full Diff (capped at 500 lines — read specific files directly if more detail needed)
```
!`git diff main 2>/dev/null | head -500 || git diff HEAD~1 | head -500`
```

## Instructions

1. Read the diff and changed files above
2. Detect GitHub owner/repo from git remote. Extract Jira key from branch name. Read Jira cloud ID from CLAUDE.md context.
3. Extract the Jira ticket key from the current branch name
   (e.g. feat/TDP-6-category-tags → TDP-6)
4. Generate the following:

---

**PR Title:**
Use conventional commit format with Jira key: `feat({KEY}-X): short description`

**PR Description:**

## What this PR does
2-3 sentences explaining the change in plain English.

## Why
Why this change was needed — reference the Jira ticket.

## Changes
List every file created or modified with one line explaining why:
- `path/to/file.yml` — reason
- `path/to/file.php` — reason

## Test Plan
How to manually verify this works:
1. Step by step instructions
2. What to look for

## Automated Tests
- Which Playwright tests cover this
- Which PHPUnit tests cover this

## Risk Level
Low / Medium / High — reason

Resolves {KEY}-X
Jira: https://{jira.cloud_id}/browse/{KEY}-X

---

5. Push the branch and create the PR using gh CLI:
   ```bash
   git push -u origin $(git branch --show-current)
   ```
   Then create the PR:
   ```bash
   gh pr create --title "feat({KEY}-X): short description" --body "PR description" --base main
   ```

6. Confirm the PR URL with the user.

## Important Rules
- Always reference the Jira ticket with "Resolves {KEY}-X" and the Jira link
- Never raise a PR without tests existing or a documented manual test plan
- Always use conventional commit format with Jira key: feat({KEY}-X):
- Never include sensitive data in PR descriptions
- Never add attribution stamps to PR descriptions
- Always use gh CLI for GitHub operations — never use GitHub MCP tools
