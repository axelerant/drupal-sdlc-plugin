<!-- SOURCE OF TRUTH: This file. Mirror changes to Confluence: https://axelerant.atlassian.net/wiki/spaces/AH/pages/5886443525 -->

# Troubleshooting

> **Quickest fix for most issues:** Run `onboarding` — it checks all common failure points and gives you the exact fix for each one.

Each entry: **Symptom → Cause → Fix**

---

## Node.js / MCP servers fail to start

**Both `github` and `playwright` show as `✘ failed` in `/mcp`**
Cause: Node.js is below v18. MCP servers require Node 18+.
Fix:
```shell
node --version   # check current version
nvm install 20 && nvm alias default 20
```
Then restart Claude Code completely.

**MCPs show `✘ failed` but Node is 18+**
Cause: `enableAllProjectMcpServers` is not set in `.claude/settings.local.json`.
Fix: Run `onboarding` — it sets this automatically. Or add manually:
```json
{ "enableAllProjectMcpServers": true }
```
Then restart Claude Code.

---

## Atlassian MCP

**Claude says it cannot find Jira tools / Atlassian MCP not connected**
Cause: The MCP server lost its connection (common after Claude Code updates).
Fix: Settings → MCP Servers → Atlassian → Disconnect → Connect again → re-authorize.

**Atlassian MCP was working, stopped after a Claude Code update**
Same fix as above. Your OAuth authorization carries over — no need to re-approve permissions.

**Authorization fails during OAuth**
Cause: Signed into Atlassian with a personal account.
Fix: Log out, log back in with `yourname@axelerant.com`, then retry.

**Ticket returns but shows empty fields**
The MCP is working. The Jira ticket itself is empty — verify in Jira.

---

## GitHub / gh CLI

**`gh auth status` fails or `gh` not found**
Fix: Install from [cli.github.com](https://cli.github.com/), then `gh auth login`.

**GitHub operations return "Not Found" on private repos**
Cause: `GITHUB_TOKEN` not set or has insufficient scopes.
Fix: Check `echo $GITHUB_TOKEN`. If missing, add to `~/.zshrc` and restart Claude Code. If set, regenerate with `repo` + `read:org` scopes.

**Token is set but Claude still can't see it**
Cause: Claude Code reads env vars at launch.
Fix: `source ~/.zshrc`, then close and fully reopen Claude Code.

**Org repos return 404 errors**
Cause: `read:org` scope missing.
Fix: Regenerate token with `read:org` ticked, update `~/.zshrc`, restart.

**Token expired**
Fix: Regenerate at [github.com/settings/tokens](https://github.com/settings/tokens), update `~/.zshrc`, restart Claude Code.

---

## Playwright MCP

**Visual verification screenshots not captured during `validate`**
Cause: Node.js below v18, or `.mcp.json` missing from project root.
Fix: Check `node --version` (must be v18+). Run `onboarding` — it creates `.mcp.json` automatically.

**Playwright tests pass locally but fail in CI**
Cause: `BASE_URL` in `ci.yml` doesn't match the actual DDEV site URL.
Fix: Update `BASE_URL` in `.github/workflows/ci.yml`. Use relative paths in tests (`/page-path` not absolute URLs).

---

## Plugin installation

**Skills don't appear after installing the plugin**
Fix: Run `/reload-plugins`. If still missing, close Claude Code and reopen.

**Plugin shows old version or missing skills**
Fix:
```
/plugin marketplace update drupal-sdlc-plugin
/reload-plugins
```
Or enable auto-update: `/plugin` → Marketplaces → `drupal-sdlc-plugin` → Enable auto-update.

**`/plugin marketplace add` returns a network error**
Cause: GitHub not reachable.
Fix: Check internet connection. Verify `https://github.com/axelerant-os/drupal-sdlc-plugin` is accessible.

---

## CI & Jira automation

**CI fails immediately with "You must set DDEV_PROJECT_NAME"**
Fix: Open `.github/workflows/ci.yml`, update `DDEV_PROJECT_NAME` and `BASE_URL`. Commit and push.

**CI fails on `config:import` step**
Fix: Run `ddev drush config:status` locally. If it shows differences, run `ddev drush config:export -y`, commit, and push.

**Jira ticket doesn't transition to Done after PR merge**
Fix: Check GitHub Secrets — `JIRA_USER_EMAIL`, `JIRA_API_TOKEN`, `JIRA_BASE_URL` must all be set. Branch name must contain a Jira key (e.g. `feat/KEY-XX-description`).

**Jira API token rejected**
Fix: Create a new token at [id.atlassian.com/manage-profile/security/api-tokens](https://id.atlassian.com/manage-profile/security/api-tokens), update the `JIRA_API_TOKEN` GitHub Secret.

---

## Config & Drush

**`config:status` shows differences after import**
Fix: Run `ddev drush config:export -y`, then `git diff config/sync/`. Commit the exported version.

**`config:import` fails with a UUID mismatch**
Fix: Remove `uuid:` keys from hand-written config files. Let `config:export` add them.

**Quality command not found**
Fix: Check the `scripts` block in `composer.json`. If your quality command differs from what's detected, add an override to `CLAUDE.md`:
```markdown
## Overrides
- Quality command: `ddev exec vendor/bin/grumphp run`
```

---

## Migration from v1.0 (drupal-claude.yml)

If you have a `drupal-claude.yml` from the old setup, run `onboarding` — it reads the values from it, migrates them to `CLAUDE.md`, and tells you to delete the file. After migration, `drupal-claude.yml` is no longer needed.
