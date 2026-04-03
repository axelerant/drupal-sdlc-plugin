# Configuration Reference

All project-specific values are **auto-detected at runtime**. No configuration file is needed — the plugin discovers your project setup automatically.

## Runtime Detection

### Drush Prefix

| Project Structure | Detected Prefix |
|---|---|
| `.ddev/` directory exists | `ddev drush` |
| `.lando.yml` exists | `lando drush` |
| `.docksal/docksal.env` exists | `fin drush` |
| None of the above | `drush` |

### Quality Command

| Indicator | Detected Command |
|---|---|
| `composer.json` has `scripts.quality` | `{tool} composer run-script quality` |
| `grumphp.yml` or `grumphp.yml.dist` exists | `{tool} exec vendor/bin/grumphp run` |
| Neither found | Not detected — user will be warned |

Where `{tool}` is `ddev`, `lando`, or empty based on the local dev tool detection above.

### GitHub Owner/Repo

Auto-detected from `git remote get-url origin`. Parses both HTTPS and SSH remote URLs:
- `https://github.com/my-org/my-repo.git` → owner: `my-org`, repo: `my-repo`
- `git@github.com:my-org/my-repo.git` → owner: `my-org`, repo: `my-repo`

### Jira Cloud ID

Written into `CLAUDE.md` during onboarding (under `## Drupal SDLC Plugin Configuration`). Since CLAUDE.md is committed to git and loaded automatically every session, the cloud ID is available to all skills without any file reads or per-user setup.

### Jira Project Key

Extracted from the ticket key argument (e.g., `TDP-4` → `TDP`) or from the current branch name (e.g., `feat/TDP-4-add-blog` → `TDP`). No configuration needed.

## CLAUDE.md — Optional Context

The following information is optional and lives in `CLAUDE.md` as plain text sections. The onboarding skill auto-generates these during first setup:

| Section | Purpose | How to customize |
|---|---|---|
| Project Overview | Project description for context | Edit the section in CLAUDE.md |
| Jira Project | Jira project name, key, site | Auto-generated during onboarding |
| GitHub Repo | Owner, repo, URL | Auto-detected from git remote |
| Protected Files | Files that should never be modified | Edit the list in CLAUDE.md |
| Entity Types | Content types, taxonomies, paragraphs | Auto-detected via drush during onboarding |
| API Integrations | External APIs the project connects to | Add manually to CLAUDE.md if needed |
| High-Risk Modules | Modules needing extra review | Add manually to CLAUDE.md if needed |

## Per-User Local Files

| File | Purpose | Created by |
|---|---|---|
| `.claude/settings.local.json` | `enableAllProjectMcpServers: true` | Onboarding |

These files are gitignored and must be set up by each developer via `/drupal-sdlc:onboarding`.

## Overriding Detection

If auto-detection produces wrong results (e.g., non-standard project structure), add overrides to CLAUDE.md:

```markdown
## Overrides
- Drush prefix: `custom-tool drush`
- Quality command: `custom-tool exec vendor/bin/grumphp run`
```

Skills read CLAUDE.md at the start of every session and will respect explicit overrides.
