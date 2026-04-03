# Contributing

## Releasing a new version

The plugin uses git tags for versioning. When users install or auto-update the plugin, they get the code at the latest tag — not the latest commit on `main`. This means **you must cut a release tag** after merging changes, or users won't see them.

### Before releasing

1. Ensure all changes are merged to `main` and CI is green
2. Update `CHANGELOG.md` with the new version section and today's date:
   ```markdown
   ## [x.y.z] - YYYY-MM-DD

   ### Added / Changed / Fixed
   - Description of change
   ```
3. Push the CHANGELOG update to `main`

### To release (one-click via GitHub Actions)

4. Go to **GitHub → Actions → Release → Run workflow**
5. Enter the version number (e.g. `1.1.2`) → click **Run workflow**

The workflow will automatically:
- Bump the version in `marketplace.json` and `plugins/drupal-sdlc/.claude-plugin/plugin.json`
- Commit the version bump to `main`
- Create and push the git tag (e.g. `v1.1.2`)
- Create a GitHub release with auto-generated notes

### After releasing

6. Update Confluence — two pages need updating:
   - **Main page** (`Drupal SDLC Plugin`): change `Current version: x.y.z`
   - **5. Changelog**: add the new version section at the top

### Version numbering

Follow [Semantic Versioning](https://semver.org/):
- **Patch** (x.y.**z**) — bug fixes, doc corrections, removing wrong requirements
- **Minor** (x.**y**.0) — new skills, new features, backwards-compatible changes
- **Major** (**x**.0.0) — breaking changes that require users to update their setup
