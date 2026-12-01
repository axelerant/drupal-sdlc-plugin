# Changelog

## [Unreleased]

### Fixed
- Protected file guard (`PreToolUse` hook) now actually blocks writes to `settings.php`, `settings.ddev.php`, `*.install` and `config_split.config_split.*` files. It exited with code 1, which Claude Code treats as a non-blocking error, so the write still happened. It now exits with code 2 and prints the reason to stderr so Claude sees it.

## [1.0.0] - 2026-04-07

### Added
- Initial release of the Axelerant Drupal SDLC Plugin for Claude Code
- 11 skills: onboarding, work-on-jira-ticket, spec-writer, config-builder, module-scaffolder, test-writer, validate, code-quality-fixer, pr-creator, pr-reviewer, hotfix
- Onboarding skill: post-install setup with 8-point checklist and auto-creation of CLAUDE.md and .mcp.json config files
- Iteration logs for config-builder, validate, and work-on-jira-ticket — stores project-specific learnings across sessions
- Pre/Post tool hooks: protected file guard, PHP syntax check on save
- 3 rules: config-yaml-patterns, custom-module-patterns, api-integration-patterns
- Permissions allowlist for Drupal/Jira/GitHub MCP tools
- Playwright MCP server configuration (created by onboarding)
- CI templates: GitHub Actions for testing and automatic Jira transition on merge
- Full documentation suite

### Changed
- All skills read runtime values (`drush_prefix`, `quality_command`, `github_owner`, `github_repo`, `jira_cloud_id`) from CLAUDE.md — no auto-detection overhead on every invocation
- `validate`: Config round-trip diff scoped to feature-changed files only (not the full `config/sync/` directory)
- `validate`: Playwright split into Step 7a (feature-scoped fast pass) and Step 7b (full suite gate — only runs when called from `work-on-jira-ticket`)
- `spec-writer`: Project context (content types, modules, views) cached 24h in `.claude/context-cache.md` — delete file to force refresh
- `pr-reviewer`: Diff loaded in focused sections — stats first, then PHP/high-risk files in full, then YAML capped at 300 lines
- `pr-creator`: Full diff capped at 500 lines

### Fixed
- `spec-writer`: Subshell `( ... )` used instead of brace grouping `{ ... }` in context-cache shell command — brace grouping was blocked by the PostToolUse hook
- Onboarding: Removed GITHUB_TOKEN requirement — gh CLI auth is sufficient
- Onboarding: GitHub MCP server removed from generated `.mcp.json` template; gh CLI handles all GitHub operations
- Node.js 18+ check added as first onboarding step (blocker if below v18)
- CI workflow fails fast with clear message if `DDEV_PROJECT_NAME` or `BASE_URL` are not set
