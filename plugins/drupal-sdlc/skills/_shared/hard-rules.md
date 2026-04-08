# Hard Rules

These rules apply across all skills and must never be bypassed.

## Protected Files — NEVER modify without explicit user approval
- `web/sites/default/settings.php`
- `web/sites/default/settings.ddev.php`
- `*.install` files
- `config_split.config_split.*.yml`

## Config YAML
- Never write UUID values — let `config:export` generate them
- Never write `_core` keys — only present on core-provided configs
- Always run `config:export` after `config:import` — exported files are the source of truth
- `config:status` must be clean before committing

## Testing
- Always use `loginAsAdmin()` from `tests/playwright/helpers/auth.ts` — never write inline login code
- Save screenshots to `tests/playwright/test-results/screenshots/`
- Never proceed to PR creation if any test is failing

## Workflow
- On any step failure: present error to user, do NOT proceed
- If blocked by something requiring human input — stop and ask clearly
