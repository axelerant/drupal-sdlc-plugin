# Changelog

## [1.1.3] - 2026-04-07

### Fixed
- `spec-writer`: Replace brace grouping `{ ... }` with subshell `( ... )` in context-cache shell command — brace grouping was blocked by the PostToolUse hook

## [1.1.2] - 2026-04-07

### Changed
- All skills now read runtime values (`drush_prefix`, `quality_command`, `github_owner`, `github_repo`, `jira_cloud_id`) from CLAUDE.md instead of auto-detecting via shell commands on every invocation — reduces token usage and speeds up skill startup
- `validate`: Config round-trip diff now scoped to only the config files changed in the current feature (not the full `config/sync/` directory)
- `validate`: Playwright step split into Step 7a (feature-scoped fast pass) and Step 7b (full suite — only runs when called as the pre-PR gate from `work-on-jira-ticket`)
- `spec-writer`: Existing project context (content types, modules, views) cached for 24h in `.claude/context-cache.md` instead of querying Drush on every invocation
- `pr-reviewer`: PR diff split into stats + PHP/high-risk files + YAML (capped at 300 lines) instead of loading the full diff at once
- `pr-creator`: Full diff capped at 500 lines

## [1.1.1] - 2026-04-03

### Fixed
- Removed GITHUB_TOKEN requirement from onboarding — gh CLI auth is sufficient
- Removed GitHub MCP server from generated .mcp.json template; gh CLI handles all GitHub operations

## [1.1.0] - 2026-04-01

### Added
- Onboarding skill: post-install setup verification with 8-point checklist and auto-creation of config files
- Iteration logs for config-builder, validate, and work-on-jira-ticket — stores project-specific learnings across sessions
- CLAUDE.md generation from drupal-claude.yml values (onboarding appends plugin sections to `/init` output)

### Changed
- MCP servers moved from plugin-level to project-level `.mcp.json` (created by onboarding)
- Repository migrated to axelerant-os/drupal-sdlc-plugin

### Fixed
- Node.js 18+ check added as first onboarding step (blocker if below v18)
- CI workflow fail-fast guards for missing DDEV_PROJECT_NAME and BASE_URL

## [1.0.0] - 2026-03-20

### Added
- Initial release of the Axelerant Automated SDLC plugin for Claude Code
- 11 skills: onboarding, work-on-jira-ticket, spec-writer, config-builder, module-scaffolder, test-writer, validate, code-quality-fixer, pr-creator, pr-reviewer, hotfix
- Pre/Post tool hooks: protected file guard, PHP syntax check on save
- 3 rules: config-yaml-patterns, custom-module-patterns, api-integration-patterns
- Templates: drupal-claude.yml, CLAUDE.md, CI workflow, Jira transition workflow
- Permissions allowlist for Drupal/Jira/GitHub MCP tools
- Playwright MCP server configuration
- Full documentation suite
