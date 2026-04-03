<!-- SOURCE OF TRUTH: This file. Mirror changes to Confluence: https://axelerant.atlassian.net/wiki/spaces/AH/pages/5886083085 -->

# Getting Started

Seven steps. No config files to fill in — onboarding auto-detects your project.

---

## Step 1 — Check Node.js 18+

```shell
node --version
```

Must be `v18.x.x` or higher. If not:

```shell
nvm install 20 && nvm alias default 20
```

No nvm? Install from [nodejs.org](https://nodejs.org) (LTS).

---

## Step 2 — Set up gh CLI and GITHUB_TOKEN

Install the [GitHub CLI](https://cli.github.com/) if you haven't already, then authenticate:

```shell
gh auth login
```

Generate a GitHub personal access token at [github.com/settings/tokens](https://github.com/settings/tokens):
- Type: **Classic**
- Scopes: `repo` + `read:org`

Add it to your shell profile:

**zsh (most common):**
```shell
echo 'export GITHUB_TOKEN=ghp_your_token_here' >> ~/.zshrc
source ~/.zshrc
```

**bash:**
```shell
echo 'export GITHUB_TOKEN=ghp_your_token_here' >> ~/.bash_profile
source ~/.bash_profile
```

**fish:**
```shell
set -Ux GITHUB_TOKEN ghp_your_token_here
```

> This only needs to be done once per machine.

---

## Step 3 — Connect Atlassian MCP

In Claude Code: **Settings → MCP Servers → Add Server → search "Atlassian" → Connect**

Authorize with your Axelerant Atlassian account. This is a one-time OAuth flow.

> This only needs to be done once per machine.

---

## Step 4 — Install the plugin

Run these inside a Claude Code session opened from your Drupal project directory:

```
/plugin marketplace add axelerant-os/drupal-sdlc-plugin
/plugin install drupal-sdlc@axelerant-os/drupal-sdlc-plugin
/reload-plugins
```

Enable auto-updates so you always get the latest version: `/plugin` → Marketplaces → `drupal-sdlc-plugin` → Enable auto-update.

---

## Step 5 — Run /init then onboarding

First, generate a `CLAUDE.md` with your project's context:

```
/init
```

Then run onboarding — it checks your setup and auto-detects your project values (drush prefix, quality command, GitHub owner/repo, Jira cloud ID):

```
run onboarding
```

Onboarding will:
- Create `.mcp.json` (Playwright MCP config)
- Create `.claude/settings.local.json` (`enableAllProjectMcpServers: true`)
- Append SDLC workflow sections to `CLAUDE.md` using auto-detected values

After onboarding creates files, **restart Claude Code** and re-run `run onboarding` to verify all checks pass.

---

## Step 6 — Commit and share with your team

```shell
git add .mcp.json CLAUDE.md
git commit -m "chore: add Claude SDLC plugin config"
git push
```

Team members only need to run Steps 1–4 once per machine (Node, gh CLI, Atlassian MCP, install plugin), then `run onboarding` in the project — it detects that setup is already done and skips auto-detection.

---

## Step 7 — Set up CI

```shell
mkdir -p .github/workflows
```

Copy both workflow templates from the [plugin repository](https://github.com/axelerant-os/drupal-sdlc-plugin/tree/main/plugins/drupal-sdlc/templates):
- `ci.yml` → `.github/workflows/ci.yml`
- `jira-transition.yml` → `.github/workflows/jira-transition.yml`

In `ci.yml`, update these two values:

```yaml
env:
  DDEV_PROJECT_NAME: your-ddev-project-name   # from `ddev describe`
  BASE_URL: https://your-project.ddev.site     # from `ddev describe`
```

`jira-transition.yml` works as-is — no edits needed.

Add three secrets in your GitHub repo (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `JIRA_USER_EMAIL` | Your Axelerant email |
| `JIRA_API_TOKEN` | Generate at [id.atlassian.com/manage-profile/security/api-tokens](https://id.atlassian.com/manage-profile/security/api-tokens) |
| `JIRA_BASE_URL` | `https://axelerant.atlassian.net` |

Commit and push the workflow files. CI will run on every PR, and Jira tickets will transition to Done automatically on merge.

---

## You're ready

```
work on jira ticket KEY-X
```

Something not working? Run `onboarding` — it diagnoses most issues automatically. Or see [Troubleshooting](troubleshooting.md).
