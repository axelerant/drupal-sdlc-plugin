# Getting Started

## Prerequisites

- **Claude Code CLI** installed and authenticated
- **DDEV** installed and working
- **Drupal 10 or 11** project with Composer
- **GitHub repository** for your project
- **Node.js 20+** for Playwright tests
- **Jira project** (optional but recommended for full workflow)

## Step 1: Install the Plugin

```
/plugin marketplace add axelerant-os/drupal-sdlc-plugin
/plugin install drupal-sdlc@axelerant-os/drupal-sdlc-plugin
```

## Step 2: Run Onboarding

Run `/drupal-sdlc:onboarding` — it auto-detects your project settings (drush prefix, quality command, GitHub owner/repo, entity types), sets up MCP servers, and generates CLAUDE.md sections. No configuration files to fill in manually.

## Step 3: Set Up CI

### Copy workflow files

```bash
mkdir -p .github/workflows
cp <plugin-path>/templates/ci.yml .github/workflows/ci.yml
cp <plugin-path>/templates/jira-transition.yml .github/workflows/jira-transition.yml
```

> ⚠️ Required edit before CI will run: Open `.github/workflows/ci.yml` and update
> `DDEV_PROJECT_NAME` and `BASE_URL` on lines 8–9. The workflow will fail immediately
> with a clear error until these are set.

### Update CI configuration

Edit `.github/workflows/ci.yml`:
- Set `DDEV_PROJECT_NAME` to your DDEV project name
- Set `BASE_URL` to your DDEV site URL

### Set GitHub Secrets

In your GitHub repository settings, add these secrets:
- `JIRA_USER_EMAIL` — your Jira account email
- `JIRA_API_TOKEN` — generate at https://id.atlassian.com/manage-profile/security/api-tokens
- `JIRA_BASE_URL` — your Jira instance URL (e.g. `https://mycompany.atlassian.net`)

## Step 4: Set Up MCP Servers

The plugin requires Playwright MCP (included automatically) and Atlassian MCP for Jira. GitHub operations use the `gh` CLI.

### Playwright MCP (included)

No action needed — the plugin's `.mcp.json` configures this automatically.

### gh CLI (required for PRs)

Install the GitHub CLI and authenticate:
```bash
# Install: https://cli.github.com/
gh auth login
```
Choose "GitHub.com", "HTTPS", and authenticate via browser.
Verify with `gh auth status`.

### Atlassian MCP (required for Jira)

Atlassian MCP is a Claude-managed integration. To connect it:
1. Open Claude Code settings
2. Go to MCP Servers → Add Server
3. Search for "Atlassian" and connect your Atlassian account
4. Authorize access to your Jira instance

Once connected, the plugin's skills can read tickets, post comments, and transition issues automatically.

### Verify MCP connections

Test each MCP server works:
- **GitHub:** Run `gh pr list` in your terminal to verify authentication
- **Atlassian:** Ask Claude "read Jira ticket {KEY}-1" — should return the ticket
- **Playwright:** Run `/drupal-sdlc:validate` — visual verification step should work

## Step 5: Verify Installation

1. Start a new Claude Code session in your project
2. Type `/` and verify you see the plugin skills (e.g. `drupal-sdlc:validate`)
3. Run `/drupal-sdlc:validate` to verify the quality checks work
4. Try: `work on jira ticket PROJ-1` to test the full workflow

## Verification Checklist

- [ ] `CLAUDE.md` exists in project root with SDLC sections
- [ ] CI workflows are in `.github/workflows/`
- [ ] GitHub secrets are configured
- [ ] Plugin skills appear in `/` menu
- [ ] `/drupal-sdlc:validate` runs successfully
- [ ] Atlassian MCP can read Jira tickets
- [ ] gh CLI is authenticated (`gh auth status`)
