# Test Workflow

## Playwright Tests

```bash
cd tests/playwright && npx playwright test {test-files} --reporter=list 2>&1
```
- Use `loginAsAdmin()` from `helpers/auth.ts` — never write inline login code
- If tests fail: diagnose, fix root cause, re-run until all pass
- If no tests exist for the affected area: use test-writer skill to generate them first

## PHPUnit Tests (if PHP was written)

```bash
{tool_prefix} phpunit web/modules/custom 2>&1
```
- If tests fail: fix and re-run until all pass
- If no tests exist: use test-writer skill to generate them

## Pre-existing Failures
- Use `git stash` to verify which failures existed before your changes
- Only fix failures introduced by the current ticket
- Document any pre-existing failures in the PR description
