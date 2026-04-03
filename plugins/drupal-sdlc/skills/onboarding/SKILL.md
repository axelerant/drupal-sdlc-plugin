---
name: onboarding
description: "Run post-install setup for the drupal-sdlc plugin. Auto-detects project values, verifies gh CLI and MCP connectivity. Use after installing the plugin on a new project, or when MCPs show as failed."
argument-hint: "(no arguments needed)"
---

# Plugin Onboarding

Run all setup checks, auto-detect project values, and fix what's missing. Go through every check in order. Do not skip any.

## Setup Mode Detection
```
!`grep -c "## Drupal SDLC Workflow" CLAUDE.md 2>/dev/null || echo "0"`
```
```
!`test -f drupal-claude.yml && echo "LEGACY_YAML_EXISTS" || echo "NO_LEGACY_YAML"`
```

If the SDLC workflow count is 0: this is **FIRST USER** setup.
If > 0: this is **TEAM MEMBER** setup (skip Check 6 auto-detection, skip Check 7 CLAUDE.md generation).
If `drupal-claude.yml` exists: this is a **MIGRATION** — read values from it instead of auto-detecting.

---

## Instructions

You are setting up the drupal-sdlc plugin for this project. Run each check, report the result clearly, and provide the exact fix for anything that fails.

Use this format for each check:
- Pass: **Check N — Name**: one-line result
- Fail: **Check N — Name**: what's wrong + exact fix

At the end, show a summary table and tell the user what to do next.

---

### Check 0 — Node.js version (BLOCKER)

Run:
```bash
node --version 2>/dev/null || echo "NOT FOUND"
```

Extract the major version number. It must be **18 or higher**.

**If 18+:** Pass. Continue.

**If below 18 or NOT FOUND:** STOP. This is a hard blocker — nothing else will work.

Tell the user:
> Node.js 18+ is required. The Playwright MCP server cannot start on older versions.
>
> If you use nvm:
> ```shell
> nvm install 20
> nvm alias default 20
> ```
> If you don't have nvm, install Node.js from https://nodejs.org
>
> Then **restart Claude Code** and re-run `onboarding`.

Do NOT continue to the remaining checks if Node is too old.

---

### Check 1 — gh CLI authentication (BLOCKER)

Run:
```bash
gh auth status 2>&1
```

**If authenticated:** Pass. Continue.

**If not authenticated or gh not found:** Fail. Tell the user:

> `gh` CLI is not authenticated (or not installed). This is used for creating PRs and posting review comments.
>
> Install: https://cli.github.com/
> Then authenticate:
> ```shell
> gh auth login
> ```
> Choose "GitHub.com", "HTTPS", and authenticate via browser.
> Then re-run `onboarding`.

Do NOT stop here — continue with the remaining checks so the user sees the full picture.

---

### Check 2 — .mcp.json at project root

Run:
```bash
cat .mcp.json 2>/dev/null | head -1 || echo "NOT FOUND"
```

**If found:** Pass. Continue.

**If NOT FOUND:** Auto-create it.

Find the plugin template:
```bash
ls ~/.claude/plugins/cache/drupal-sdlc-plugin/drupal-sdlc/*/templates/mcp.json 2>/dev/null | tail -1
```

Copy that file to `.mcp.json` in the current project root.

If the template is also not found, create `.mcp.json` with this exact content:
```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    }
  }
}
```

Tell the user:
> `.mcp.json` has been created. Commit this file to git so your team members get it too.

---

### Check 3 — enableAllProjectMcpServers

Run:
```bash
cat .claude/settings.local.json 2>/dev/null | grep -c enableAllProjectMcpServers || echo "0"
```

**If found (count > 0):** Pass. Continue.

**If NOT found (0):** Fix it automatically.

Read `.claude/settings.local.json` if it exists, add `"enableAllProjectMcpServers": true` to the JSON, and write it back.

If the file doesn't exist, create `.claude/settings.local.json` with:
```json
{
  "enableAllProjectMcpServers": true
}
```

Tell the user:
> `enableAllProjectMcpServers` has been enabled. This allows the project's MCP servers to start automatically. **Restart Claude Code** for this to take effect.

---

### Check 4 — Playwright MCP connectivity

Check if the Playwright MCP tools are available by trying to use browser_navigate or browser_take_screenshot.

If Playwright MCP tools are not available, tell the user:
> Playwright MCP is not connected. This usually means:
> 1. `.mcp.json` was just created — restart Claude Code to load it
> 2. `enableAllProjectMcpServers` was just set — restart Claude Code
> 3. npx can't find the package — run `npx @playwright/mcp@latest --help` in your terminal to test

---

### Check 5 — Atlassian MCP connectivity + OAuth

Use Atlassian MCP `atlassianUserInfo` to verify the connection is active.

**If it returns user info:** Pass. Continue.

**If it fails:** Tell the user:
> Atlassian MCP is not connected. This is required for Jira integration. To fix:
> 1. Open Claude Code Settings (gear icon)
> 2. Go to MCP Servers
> 3. Find Atlassian → click Connect (or Disconnect → Connect again)
> 4. Authorize with your Atlassian account
>
> Then re-run `onboarding`.

---

### Check 6 — Auto-detect project values and cache Jira cloud ID

**Skip this check for TEAM MEMBER setup** (SDLC sections already exist in CLAUDE.md). Jump to Check 6b.

#### Check 6a — FIRST USER: Auto-detect everything

Run all detection commands:

**Drush prefix:**
```bash
if [ -d ".ddev" ]; then echo "ddev drush"; elif [ -f ".lando.yml" ]; then echo "lando drush"; elif [ -f ".docksal/docksal.env" ]; then echo "fin drush"; else echo "drush"; fi
```

**Quality command:**
```bash
P=""; if [ -d ".ddev" ]; then P="ddev"; elif [ -f ".lando.yml" ]; then P="lando"; fi; if grep -q '"quality"' composer.json 2>/dev/null; then echo "$P composer run-script quality"; elif [ -f "grumphp.yml" ] || [ -f "grumphp.yml.dist" ]; then echo "$P exec vendor/bin/grumphp run"; else echo "not detected"; fi
```

**GitHub owner/repo:**
```bash
git remote get-url origin 2>/dev/null | sed 's|.*github\.com[:/]\([^/]*\)/\([^.]*\).*|owner: \1\nrepo: \2|'
```

**Entity types** (if local dev environment is running):
```bash
DRUSH="drush"; if [ -d ".ddev" ]; then DRUSH="ddev drush"; elif [ -f ".lando.yml" ]; then DRUSH="lando drush"; fi
$DRUSH entity:bundles --entity-type=node 2>/dev/null || echo "Site not running — entity types will be detected later"
$DRUSH entity:bundles --entity-type=taxonomy_term 2>/dev/null
```

**MIGRATION MODE:** If `drupal-claude.yml` exists, read values from it instead of auto-detecting:
```bash
cat drupal-claude.yml 2>/dev/null | grep -E '(drush_prefix|quality_command|owner|repo|cloud_id|project_key):'
```
Use these values for CLAUDE.md generation below.

**Jira cloud ID:** Use Atlassian MCP `getAccessibleAtlassianResources` to query available Jira sites.
- If exactly one site: use it automatically
- If multiple sites: present the list and ask the user to pick one
- This value will be written into CLAUDE.md in Check 7 — no separate file needed

Present ALL detected values to the user and ask for confirmation before proceeding:
> **Detected project values:**
> - Drush prefix: `{detected}`
> - Quality command: `{detected}`
> - GitHub: `{owner}/{repo}`
> - Jira cloud ID: `{detected}` (will be written to CLAUDE.md)
>
> Does this look correct? Say "yes" to proceed or correct any values.

---

### Check 7 — CLAUDE.md generation

**Skip this check for TEAM MEMBER setup** (SDLC sections already exist).

Run:
```bash
cat CLAUDE.md 2>/dev/null | head -1 || echo "NOT FOUND"
```

#### If CLAUDE.md does NOT exist:

> `CLAUDE.md` does not exist. Run `/init` in Claude Code first — it scans your codebase and generates a CLAUDE.md with project context (stack, conventions, file structure, modules).
>
> After `/init` completes, re-run `onboarding` and I will append the SDLC workflow sections.

STOP here. Do NOT proceed to the summary.

#### If CLAUDE.md EXISTS but does NOT contain "## Drupal SDLC Workflow":

Append plugin-specific sections using the auto-detected values from Check 6.

Append the following to the END of the existing `CLAUDE.md` (do NOT overwrite what `/init` generated):

```markdown

---

## Drupal SDLC Plugin Configuration

Project values are auto-detected at runtime. No configuration file needed.

- **GitHub:** {detected_owner}/{detected_repo}
- **Jira cloud ID:** {detected_jira_cloud_id}
- **Drush prefix:** `{detected_drush_prefix}` (auto-detected from project structure)
- **Quality command:** `{detected_quality_command}` (auto-detected from composer.json)

## Drupal SDLC Workflow — Follow This Every Time
1. Read the Jira ticket using Atlassian MCP
2. Use the spec-writer skill to generate the implementation plan
3. Post the spec as a comment on the Jira ticket
4. Transition the ticket to In Progress
5. Switch to main and pull latest: `git checkout main && git pull origin main`
6. Create a branch: feat/{TICKET_KEY}-short-description
7. Build using config-builder and/or module-scaffolder skills
8. Run the validate skill after every change
9. Use test-writer to generate and run tests
10. Use pr-creator to raise the PR
11. Use pr-reviewer to review and post review comment on PR
12. Post PR link back to Jira ticket
13. Notify user — ready for final review and merge
14. After merge — GitHub Action automatically transitions Jira ticket to Done

## Trigger Command
To start the full workflow:
```
work on jira ticket KEY-X
```

## AI Guardrails
- NEVER modify any file not explicitly required by the current task
- Always show a diff before making changes
- Always state risk level: Low / Medium / High
- Ask before touching more than one module at a time
- NEVER write UUID values in config YAML — let config:export generate them

## Protected Files — NEVER modify without explicit approval
- web/sites/default/settings.php
- web/sites/default/settings.ddev.php
- *.install files
- config_split.config_split.*.yml

## Config Management — ALWAYS follow this order
1. {detected_drush_prefix} config:import -y
2. {detected_drush_prefix} config:export -y
3. {detected_drush_prefix} config:status (must show "No differences")
Always commit post-export files — never hand-written config YAML.

## Known Pitfalls

1. **Never hand-craft UUIDs in config YAML** — config:export adds them after import.
2. **Never write inline login in Playwright tests** — use loginAsAdmin() from helpers/auth.ts.
3. **Always run config:export after config:import** — commit the exported version, never hand-written.
4. **Save screenshots to** tests/playwright/test-results/screenshots/ — never the project root.
5. **Never use #edit-submit** — use getByRole('button', { name: 'Save' }).
6. **CKEditor body field** — use page.getByRole('textbox', { name: 'Rich Text Editor' }), never #edit-body-0-value.
7. **Always post PR link back to Jira** after raising a PR.
8. **Jira Done transition is automatic** — GitHub Action handles it on merge. Do NOT manually transition.
9. **Always use gh CLI** for GitHub operations — never use GitHub MCP tools.
10. **Never add attribution stamps** — no "Generated with Claude Code" in PRs, reviews, or Jira comments.
```

Replace all `{detected_*}` placeholders with actual values from Check 6. APPEND to the existing file — do not overwrite.

**MIGRATION MODE:** If `drupal-claude.yml` exists, after successful generation tell the user:
> Your `drupal-claude.yml` values have been migrated to CLAUDE.md. You can safely delete `drupal-claude.yml` and commit the change.

Tell the user:
> SDLC workflow sections have been appended to `CLAUDE.md`. Commit `.mcp.json` and `CLAUDE.md` to git. Tell your team to run `/drupal-sdlc:onboarding`.

#### If CLAUDE.md EXISTS and ALREADY contains "## Drupal SDLC Workflow":

Pass. The plugin sections are already there. Continue.

---

### Summary

After all checks, show this table:

| Check | Status | Action needed |
|-------|--------|---------------|
| Node.js 18+ | pass/fail | — |
| gh CLI auth | pass/fail | — or fix command |
| .mcp.json | pass/created | — |
| enableAllProjectMcpServers | pass/set | — or restart |
| Playwright MCP | pass/fail | — or restart needed |
| Atlassian MCP | pass/fail | — or reconnect |
| Project detection | pass/confirmed | — |
| CLAUDE.md | pass/appended | — or run /init first |

**If any checks created files or changed settings:**
> Some files were created or settings were changed. **Restart Claude Code** and re-run `onboarding` to verify everything is connected.

**If all checks pass (FIRST USER):**
> Everything is set up. Commit `.mcp.json` and `CLAUDE.md` to git. Tell your team to run `/drupal-sdlc:onboarding`.
> Then start working:
> ```
> work on jira ticket KEY-X
> ```

**If all checks pass (TEAM MEMBER):**
> Everything is set up. You can now run:
> ```
> work on jira ticket KEY-X
> ```

---

## Hard Rules

- Run every check in order — do not skip
- Do not run `work on jira ticket` or any other skill until all checks pass
- For `.mcp.json` — copy from the plugin template or create with Playwright only
- For `CLAUDE.md` — user runs `/init` first for base context, then onboarding APPENDS SDLC sections with auto-detected values
- Never overwrite CLAUDE.md content generated by `/init` — always append to the end
- Auto-detect all project values — never ask the user to fill in config files
- Present detected values for confirmation before using them
- Write Jira cloud ID directly into CLAUDE.md — no separate cache file needed
- If `drupal-claude.yml` exists (migration), read from it and suggest deletion after migration
- Always tell the user to commit `.mcp.json` and `CLAUDE.md` to git
