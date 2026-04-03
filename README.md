# Axelerant Automated SDLC for Drupal

AI-native SDLC automation plugin for Claude Code.
Spec-first, test-first Drupal development with Jira integration.

## Quick Install

```
/plugin marketplace add axelerant-os/drupal-sdlc-plugin
/plugin install drupal-sdlc@axelerant-os/drupal-sdlc-plugin
```

## Setup

1. Run `/drupal-sdlc:onboarding` — auto-detects project settings, sets up MCP, generates CLAUDE.md
2. Authenticate `gh` CLI: `gh auth login` (if not already done)
3. Connect Atlassian MCP for Jira integration (one-time OAuth during onboarding)
4. Copy CI templates to `.github/workflows/`:
   ```
   cp <plugin-path>/templates/ci.yml .github/workflows/ci.yml
   cp <plugin-path>/templates/jira-transition.yml .github/workflows/jira-transition.yml
   ```
5. Set up GitHub secrets for Jira CI automation:
   - `JIRA_USER_EMAIL` — your Jira account email
   - `JIRA_API_TOKEN` — your Jira API token
   - `JIRA_BASE_URL` — your Jira instance URL (e.g. `https://mycompany.atlassian.net`)
6. Start working: `work on jira ticket TDP-XX`

## Skills Included

| Skill | Description |
|---|---|
| `/spec-writer` | Generate structured specs with numbered ACs and test mapping |
| `/config-builder` | Generate Drupal config YAML from plain English |
| `/module-scaffolder` | Scaffold custom Drupal modules |
| `/test-writer` | Generate Playwright and PHPUnit tests |
| `/validate` | Run quality + config round-trip + test validation |
| `/code-quality-fixer` | Fix linter violations (PHPStan, PHPCS, twigcs) |
| `/pr-creator` | Create pull requests with full context |
| `/pr-reviewer` | Review PRs with security checklist and AC coverage |
| `/work-on-jira-ticket` | Full SDLC automation: spec → build → test → PR → review |
| `/hotfix` | Urgent fix bypass workflow (skips spec for speed) |
| `/onboarding` | Post-install setup verification and auto-creation of config files |

## How It Works

1. **Read:** Fetches ticket details from Jira via MCP
2. **Spec:** Generates implementation plan with Drupal-specific constructs
3. **Approve:** Human checkpoint — you review and approve the spec
4. **Post spec:** Posts approved spec as a comment on the Jira ticket
5. **Transition:** Moves Jira ticket to In Progress
6. **Branch:** Creates feature branch from main
7. **Build:** Generates config YAML, scaffolds modules, writes code
8. **Validate:** Runs quality checks, config round-trip, visual verification
9. **Test:** Generates and runs Playwright + PHPUnit tests
10. **PR:** Creates PR with full context, test results, risk level
11. **Review:** Automated code review with security checklist
12. **Done:** You merge the PR, GitHub Action transitions Jira ticket to Done

## What's Included

- **11 skills** — full SDLC coverage from onboarding to review
- **3 rules** — Drupal config YAML, custom module, and API integration patterns
- **Hooks** — protected file guard + PHP syntax check on save
- **Permissions** — pre-configured allowlist for Drupal/Jira/GitHub tools
- **CI templates** — GitHub Actions for testing and Jira automation
- **MCP config** — Playwright browser automation

## Requirements

- Claude Code CLI
- DDEV (or compatible local development tool)
- Drupal 10 or 11
- GitHub repository
- Jira project (optional but recommended)
- Node.js 20+ (for Playwright tests)

## Documentation

**Full documentation:** [Drupal SDLC Plugin — Axelerant Handbook](https://axelerant.atlassian.net/wiki/spaces/AH/pages/5886083085/Drupal+SDLC+Plugin)

Quick reference (local):
- [Getting Started](docs/getting-started.md)
- [How It Works](docs/how-it-works.md)
- [Skills Reference](docs/skills-reference.md)
- [Configuration Reference](docs/configuration-reference.md)
- [CI Setup](docs/ci-setup.md)
- [Customization](docs/customization.md)

## License

MIT
