<!-- SOURCE OF TRUTH: This file. Mirror changes to Confluence: https://axelerant.atlassian.net/wiki/spaces/AH/pages/5885722663 -->

# Customization

## Common customizations

### Add more protected files

Edit the "Protected Files" section in `CLAUDE.md`:

```markdown
## Protected Files — NEVER modify without explicit approval
- web/sites/default/settings.php
- web/sites/default/settings.ddev.php
- web/sites/default/services.yml
- config/sync/system.site.yml
```

The hook also always blocks `.install` files and `config_split.config_split.*` regardless of this list.

### Override the quality command

If auto-detection picks up the wrong command, add an override to `CLAUDE.md`:

```markdown
## Overrides
- Quality command: `ddev exec vendor/bin/grumphp run`
```

### Add a project-level skill

Create `.claude/skills/my-skill/SKILL.md` in your project:

```markdown
---
name: my-skill
description: "What this skill does — Claude reads this to decide when to auto-trigger it."
argument-hint: "<what the user should provide>"
---

# My Skill

Instructions for Claude go here.
```

Project skills work alongside plugin skills — both are available in the same session.

---

## Advanced

### Override a plugin skill

Create a project-level skill with the same name. Claude picks up the project-level version first.

Example: override `spec-writer` with your preferred output format by creating `.claude/skills/spec-writer/SKILL.md`.

### Override a different local dev tool

The plugin auto-detects from project structure (`.ddev/` → `ddev drush`, `.lando.yml` → `lando drush`). For non-standard setups, add an override to `CLAUDE.md`:

```markdown
## Overrides
- Drush prefix: `custom-tool drush`
```

### Extend hooks

Add project-specific hooks in `.claude/settings.json` — they run alongside plugin hooks:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash -c 'your-custom-check-here'"
          }
        ]
      }
    ]
  }
}
```

### Add custom rules

Create `.claude/rules/my-rule.md` with a paths frontmatter:

```markdown
---
paths:
  - "web/themes/custom/**"
---

# Theme Patterns

Your project-specific theme conventions here.
```

### Override permissions

Add to your project's `.claude/settings.json` — merged with plugin permissions:

```json
{
  "permissions": {
    "allow": [
      "Bash(your-custom-command *)"
    ]
  }
}
```

### Customize CI workflows

The CI templates are starting points. Common additions:

```yaml
# Add a deployment step
- name: Deploy to staging
  if: github.event.pull_request.merged == true
  run: |
    # Your deployment script

# Add a custom quality tool
- name: Custom security scan
  run: ddev exec vendor/bin/security-checker check

# Change Playwright workers
- name: Run Playwright tests
  run: npx playwright test --config=tests/playwright/playwright.config.ts --workers=2
```
