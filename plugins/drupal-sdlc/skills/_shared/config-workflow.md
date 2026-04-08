# Config Workflow

After generating or modifying config YAML, always run in this exact order:

1. `{drush_prefix} config:import -y` — apply config to the database
2. `{drush_prefix} config:export -y` — re-export with authoritative UUIDs from DB
3. `{drush_prefix} config:status` — must show "No differences" before proceeding

Rules:
- Always commit the **post-export** files — never hand-written originals
- **Never write UUID values** in config YAML — leave `uuid` key absent entirely; Drupal assigns on import
- **Never write `_core` keys** — only present on core-provided configs
- If `config:status` shows differences, resolve them before committing
