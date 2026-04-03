---
paths:
  - "web/modules/custom/**"
  - "config/**/*.yml"
---

# Runtime Project Detection

All project-specific values are auto-detected at runtime. No configuration file is needed.

## Drush Prefix

Auto-detected from project structure:
- `.ddev/` directory exists → `ddev drush`
- `.lando.yml` exists → `lando drush`
- `.docksal/docksal.env` exists → `fin drush`
- None of the above → `drush`

## Quality Command

Auto-detected from composer.json scripts:
- `scripts.quality` exists → `{tool_prefix} composer run-script quality`
- `grumphp.yml` or `grumphp.yml.dist` exists → `{tool_prefix} exec vendor/bin/grumphp run`
- Where `{tool_prefix}` is `ddev`, `lando`, or empty based on local dev tool detection

## GitHub Owner/Repo

Auto-detected from: `git remote get-url origin`
Parsed to extract owner and repo from the GitHub URL.

## Jira Cloud ID

Read from CLAUDE.md (written there by onboarding as `- **Jira cloud ID:** ...`).
CLAUDE.md is committed to git and loaded automatically every session — no separate file or cache needed.

## Jira Project Key

Extracted from the ticket key argument (e.g., `TDP-4` → `TDP`) or from the current branch name (e.g., `feat/TDP-4-add-blog` → `TDP`).
