---
name: code-quality-fixer
description: "Fix PHPStan, PHPCS, twigcs, and yamllint violations from error output. Use when the user pastes linter errors, mentions GrumPHP failures, asks to fix PHPStan or PHPCS issues, or wants to resolve code quality violations."
argument-hint: "<paste error output or file path>"
---

# Code Quality Fixer

Fix PHPStan, PHPCS, twigcs, and yamllint violations in Drupal custom modules.

## Project Quality Stack

!`cat grumphp.yml.dist 2>/dev/null || cat grumphp.yml 2>/dev/null || echo "No GrumPHP config found"`

## Project Quality Command (auto-detected)
```
!`P=""; if [ -d ".ddev" ]; then P="ddev"; elif [ -f ".lando.yml" ]; then P="lando"; fi; if grep -q '"quality"' composer.json 2>/dev/null; then echo "quality_command: $P composer run-script quality"; elif [ -f "grumphp.yml" ] || [ -f "grumphp.yml.dist" ]; then echo "quality_command: $P exec vendor/bin/grumphp run"; else echo "quality_command: not detected"; fi`
```

## Errors to fix

$ARGUMENTS

## Workflow

1. Identify the error source (PHPStan, PHPCS, twigcs, or yamllint format)
2. Fix each error following the patterns below
3. Apply fixes file by file
4. Re-run the detected quality command to verify fixes

### PHPStan Fixes

| Error Pattern | Fix |
|---|---|
| Missing return type | Add `: void`, `: string`, `: array`, `: int`, `: bool`, or `: mixed` |
| Missing parameter type | Add type hint |
| Cannot access property on null | Add null check: `if ($entity === NULL) { return; }` |
| Null passed to non-nullable | Add null coalescing: `$value ?? ''` |
| Property has no type | Add typed property: `protected string $value;` |

### PHPCS Fixes (Drupal Standard)

| Error Pattern | Fix |
|---|---|
| Missing file docblock | Add `/** @file */` |
| Missing function docblock | Add `/** {@inheritdoc} */` |
| Inline control structure | Convert to braced form |
| Short array syntax | Use `[]` not `array()` |

### DrupalPractice Fixes

| Error Pattern | Fix |
|---|---|
| `\Drupal::service()` in class | Refactor to constructor injection |
| `\Drupal::config()` in class | Inject `@config.factory` |

### Twigcs / yamllint Fixes

- Twig: space after `:` in hash literals, commas between values, newline after block tags
- YAML: 2-space indentation, no trailing spaces, no duplicate keys

## Important Notes

- Only fix files in `web/modules/custom/`. Never modify contrib, core, or vendor.
- After fixing type hints, ensure method signatures match any interface or parent class.
