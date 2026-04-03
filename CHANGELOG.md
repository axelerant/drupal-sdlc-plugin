# Changelog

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
