<!-- SOURCE OF TRUTH: This file. Mirror changes to Confluence: https://axelerant.atlassian.net/wiki/spaces/AH/pages/5926322178 -->

# How It Works

## Architecture

The plugin is a single Claude Code plugin (`drupal-sdlc`) containing:

```
drupal-sdlc/
├── skills/          11 slash commands for SDLC automation
├── rules/           3 context rules for Drupal patterns
├── hooks/           Pre/Post tool hooks for safety
└── settings.json    Permissions allowlist
```

## Component Overview

### Skills (Slash Commands)

Skills are the primary interface. Each skill is a markdown file that defines a workflow with instructions, context injection, and guardrails.

| Skill | Role in Workflow |
|---|---|
| `work-on-jira-ticket` | Master orchestrator — calls all other skills in sequence |
| `spec-writer` | Generates implementation spec with Drupal-specific constructs |
| `config-builder` | Generates Drupal config YAML (fields, content types, displays) |
| `module-scaffolder` | Scaffolds custom modules (services, forms, routing) |
| `test-writer` | Generates Playwright and PHPUnit tests |
| `validate` | Runs quality checks, config round-trip, visual verification |
| `code-quality-fixer` | Fixes linter violations |
| `pr-creator` | Creates GitHub PRs with full context |
| `pr-reviewer` | Reviews PRs with security and AC coverage checks |
| `hotfix` | Streamlined urgent fix workflow |
| `onboarding` | Post-install setup verification and config file creation |

### Rules

Rules provide contextual patterns that activate based on file paths:

- **config-yaml-patterns** — activates when editing `config/**/*.yml`
- **custom-module-patterns** — activates when editing `web/modules/custom/**`
- **api-integration-patterns** — activates when editing `web/modules/custom/**`
- **runtime-detection** — always active, defines how project values are auto-detected

### Hooks

Two hook types protect code quality:

1. **PreToolUse (Edit|Write)** — blocks writes to protected files (settings.php, .install, config_split)
2. **PostToolUse (Write|Edit)** — runs `php -l` syntax check on PHP files after every edit

### MCP Servers

Onboarding creates a `.mcp.json` at your project root configuring Playwright MCP for browser automation (visual verification, screenshot capture). Atlassian MCP is configured separately via Claude Code settings (one-time OAuth). GitHub operations use the `gh` CLI.

## Workflow

```
Jira Ticket
    │
    ▼
┌──────────────┐
│ spec-writer   │  ◄── Human approval gate
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ config-builder│  and/or  ┌─────────────────┐
│              │           │ module-scaffolder │
└──────┬───────┘           └────────┬─────────┘
       │                            │
       └────────────┬───────────────┘
                    │
                    ▼
              ┌──────────┐
              │ validate  │  quality + config + screenshots
              └─────┬────┘
                    │
                    ▼
              ┌──────────┐
              │test-writer│  Playwright + PHPUnit
              └─────┬────┘
                    │
                    ▼
              ┌──────────┐
              │pr-creator │  gh CLI
              └─────┬────┘
                    │
                    ▼
              ┌──────────┐
              │pr-reviewer│  security + AC coverage
              └─────┬────┘
                    │
                    ▼
              Human Review  ◄── Human merge gate
                    │
                    ▼
              GitHub Action → Jira Done
```

## Before vs after

| Task | Before | After |
|---|---|---|
| Reading and understanding a ticket | You | Claude |
| Writing an implementation plan | You | Claude (you approve) |
| Generating config YAML | ~30 min manual | ~5 min prompt + review |
| Scaffolding a new module | Days of boilerplate | Hours including tests |
| Running quality checks | You remember (or forget) | Every change, automatically |
| Writing Playwright tests | Separate task, often skipped | Generated and run as part of build |
| Writing the PR description | You | Claude |
| Reviewing the PR | Full diff read | Claude highlights what needs attention |
| Transitioning Jira ticket | You (often forgotten) | GitHub Action on merge |

## How Context Flows

1. **CLAUDE.md** — the primary source of runtime values (`drush_prefix`, `quality_command`, `github_owner`, `github_repo`, `jira_cloud_id`), populated once by onboarding. Also enriches context with project overview, entity types, and protected files
2. Skills inject live state on demand: current branch, changed files, Playwright test results
3. **`spec-writer`** caches project context (content types, enabled modules, views) in `.claude/context-cache.md` for 24h — delete to force a refresh
4. Rules activate automatically based on file path patterns
5. Hooks fire automatically on every file edit/write

## Human Checkpoints

The workflow has two mandatory human checkpoints:

1. **After spec generation** — you must review and explicitly approve the implementation plan before anything is built
2. **After PR creation** — you must review and merge the PR yourself

The plugin will NEVER merge a PR or proceed past these checkpoints without your explicit approval.

## What Claude never does without explicit approval

- Merge a PR
- Modify `settings.php`, `settings.ddev.php`, `.install` files, or config split files
- Proceed past the spec checkpoint without your `approved`
- Write UUID values in config YAML
- Skip running tests before raising a PR

## Iteration Logs

The `config-builder`, `validate`, and `work-on-jira-ticket` skills record project-specific learnings across sessions. When Claude discovers something unique to your project (e.g., a non-standard field setup, a config import quirk), it records it. On the next run, Claude reads those logs and avoids repeating mistakes. No configuration needed — logs accumulate automatically.
