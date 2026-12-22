# SBP Plugin Registry

Official plugin & pack catalog for **[SBP — Second Brain Protocol](https://github.com/Alrevion/second-brain-protocol)** (CLI: `sb`).

**Built into `sb` by default** — no extra install needed:

```bash
sb plugins search math
sb plugins search compliance --no-exec
sb plugins info formula-verifier
sb install formula-verifier <vault>
```

AI agents can also discover plugins over MCP using the read-only **`find_plugin`** tool (returns compact 1-line rows with `id | type | ver | core | exec | license | description`; never installs executable code automatically).

---

## Submit your plugin (no Git knowledge required)

### Option 1 — Fill a 2-minute form on GitHub (easiest)
1. Click **[Issues → New issue → Submit a plugin](../../issues/new?template=submit-plugin.yml)**.
2. Paste your public GitHub repository URL, plugin type, 1-line description, license, and latest release tag.
3. Our CI checks the repo/release/checksums automatically and prepares a review entry.

### Option 2 — 1-file Pull Request (Obsidian-style)
1. Click **Add file → Create new file** in `plugins/<your-id>.json`.
2. Copy the format from any file in [`plugins/`](plugins/) (see [CONTRIBUTING.md](CONTRIBUTING.md)).
3. Open a PR — CI validates every field (`id`, `type`, `version`, `core`, HTTPS URLs, 64-hex `sha256`, `permissions`, `license`) and rebuilds [`index.json`](index.json) automatically on merge.

---

## How it works
- This repository stores **only lightweight JSON manifests** and the generated [`index.json`](index.json) — never third-party source code or binaries.
- Each plugin stays in its author's own GitHub repository under its own license, version tags, and `SHA256SUMS.txt`.
- Third-party entries are linked externally; installing an executing plugin (`executes: true`) always shows its declared `permissions` (`network`, `shell`, `paths`) first.

## License
Registry metadata/tooling is licensed under **PolyForm Noncommercial License 1.0.0** (`Copyright (c) 2026 Alrevion`) — see [LICENSE](LICENSE) and [COMMERCIAL-LICENSE.md](COMMERCIAL-LICENSE.md) (`team@alrevion.com`). Individual third-party plugins listed here retain the license declared in their own repository.
