# Jira Comment Templates

## Spec Comment (Step 3)

```markdown
## Implementation Spec — {ticket summary}

### Intent
{one sentence}

### Implementation Plan
{plan details with specific Drupal constructs named}

### Acceptance Criteria
- [ ] AC-1: criterion 1
- [ ] AC-2: criterion 2

### Files to Create/Modify
| File | Action |
|---|---|
| path/to/file | Create/Modify — reason |

### Test Plan
- Playwright: {what to test}
- PHPUnit: {what to test or "None — config only"}

### Risk Level
{Low/Medium/High} — {reason}
```

## PR Link Comment (Step 11)

```markdown
## PR Raised

**PR:** https://github.com/{github_owner}/{github_repo}/pull/{number}
**Branch:** {branch_name}
**Status:** Ready for final review and merge

**Test Results:** X/X passing
**Risk Level:** Low/Medium/High
**Files Changed:** X files

**What was built:**
{2-3 sentence summary}
```
