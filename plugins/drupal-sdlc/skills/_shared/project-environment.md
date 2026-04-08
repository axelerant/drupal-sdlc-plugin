# Project Environment

Read all runtime values from the **Drupal SDLC Plugin Configuration** section of CLAUDE.md (auto-loaded every session):
- `drush_prefix` — e.g. `ddev drush` or `drush`
- `quality_command` — e.g. `ddev composer run-script quality`
- `github_owner` and `github_repo` — from the **GitHub:** line
- `jira_cloud_id` — from the **Jira cloud ID:** line

If any value is missing from CLAUDE.md, run `/drupal-sdlc:onboarding` before continuing.
