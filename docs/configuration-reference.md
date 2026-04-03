<!-- SOURCE OF TRUTH: This file. Mirror changes to Confluence. -->

# How Auto-Detection Works

All project values are detected at runtime. No configuration file needed.

| Value | Detected from |
|---|---|
| Drush prefix | `.ddev/` → `ddev drush` / `.lando.yml` → `lando drush` / `.docksal/` → `fin drush` / fallback → `drush` |
| Quality command | `composer.json` `scripts.quality` key, or presence of `grumphp.yml` |
| GitHub owner/repo | `git remote get-url origin` |
| Jira cloud ID | Written to `CLAUDE.md` by onboarding — available every session without per-user setup |
| Jira project key | Extracted from the ticket key argument (`TDP-4` → `TDP`) or current branch name |

## Overriding detection

If auto-detection produces wrong results, add an `## Overrides` section to `CLAUDE.md`:

```markdown
## Overrides
- Drush prefix: `custom-tool drush`
- Quality command: `custom-tool exec vendor/bin/grumphp run`
```

Skills read `CLAUDE.md` at the start of every session and respect explicit overrides.

## Per-user local file

Onboarding creates `.claude/settings.local.json` with `enableAllProjectMcpServers: true`. This file is gitignored — each developer needs to run `onboarding` once per machine to get it.
