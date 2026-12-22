# Contributing a Plugin to SBP Registry

## Minimum checklist
1. Host your plugin in a public GitHub repo with a valid `pack.json` and `plugin.json` (passes `sb check`).
2. Cut a GitHub Release with a `.tar.gz` pack archive and `SHA256SUMS.txt` (compute locally with `shasum -a 256` or `sha256sum`).
3. Submit via:
   - **No-Git form:** [New issue → Submit a plugin](../../issues/new?template=submit-plugin.yml), **or**
   - **1-file PR:** add `plugins/<your-id>.json`.

## Entry schema (`plugins/<id>.json`)

```json
{
  "id": "my-plugin",
  "name": "My Plugin",
  "type": "domain-card",
  "version": "0.1.0",
  "core": ">=0.4 <0.5",
  "description": "One-line summary of what this plugin provides.",
  "repo": "https://github.com/you/sb-my-plugin",
  "executes": false,
  "permissions": { "network": false, "shell": false, "paths": [] },
  "license": "MIT",
  "author": "Your Name",
  "tags": ["keyword1", "keyword2"],
  "verified": false,
  "downloads": {
    "any": {
      "url": "https://github.com/you/sb-my-plugin/releases/download/v0.1.0/sb-pack-my-plugin.tar.gz",
      "sha256": "<64-lowercase-hex-digest>"
    }
  }
}
```

For native executable plugins (`executes: true`), provide platform keys under `downloads`: `aarch64-apple-darwin`, `x86_64-apple-darwin`, `x86_64-unknown-linux-gnu`, `x86_64-pc-windows-msvc`.

Never edit `index.json` by hand — CI regenerates it on merge.
