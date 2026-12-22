# SBP Plugin Registry

Official plugin & pack catalog for **[SBP — Second Brain Protocol](https://github.com/Alrevion/second-brain-protocol)** (CLI: `sb`).

**Built into `sb` by default** — no extra install needed:

```bash
sb plugins search math
sb plugins search compliance --no-exec
sb plugins search math --include-community   # opt-in unverified topic:sbp-plugin repos
sb plugins info formula-verifier
sb install formula-verifier <vault>
```

AI agents can also discover plugins over MCP using the read-only **`find_plugin`** tool (returns compact 1-line rows with `registry | id | type | ver | exec | license | description`; never installs executable code automatically).

Web catalog (static, zero-backend): [`docs/index.html`](docs/index.html) (`https://alrevion.github.io/sb-registry/` when GitHub Pages is enabled on `main` / `/docs`).

---

## Submit your plugin (3 easy ways)

### Option 1 — Fill a 2-minute form on GitHub (no Git required)
1. Click **[Issues → New issue → Submit a plugin](../../issues/new?template=submit-plugin.yml)**.
2. Paste your public GitHub repository URL, plugin type, 1-line description, license, and latest release tag.

### Option 2 — Namespaced 1-file Pull Request (or `sb plugins publish`)
1. Run `sb plugins publish ./path/to/pack --url https://...tar.gz --archive pack.tar.gz` (prints validated manifest; add `--submit` to open an issue/PR via your local `gh` CLI).
2. Community plugins live at `plugins/<github-owner>/<id>.json` — **bare IDs** (without `/`) are reserved for `verified: true` official entries, and `<github-owner>` must match the repo owner in `repo:` (prevents impersonation and name squatting).
3. Executing plugins (`executes: true`) require maintainer review (`verified: true`), declared `permissions`, and 64-hex `sha256` before entering curated `index.json`.

### Option 3 — Instant unverified discovery (add one GitHub topic)
Add the topic **`sbp-plugin`** to any public GitHub repository. A daily workflow indexes it into the strictly isolated **`discovered.json`** (`verified: false`, sanitized 180-char description, **never** merged into curated `index.json`, shown only with `--include-community`).

---

## Security guarantees
- Curated `index.json` holds only lightweight manifests — never third-party source code or binaries.
- `executes: true` plugins cannot enter curated `index.json` without `verified: true`, declared `permissions`, and pinned 64-hex `sha256` HTTPS download URLs.
- Auto-discovered `topic:sbp-plugin` repos stay quarantined in `discovered.json` and cannot be silently installed via bare ID.
- Teams can add private catalogs via `registries:` in `sb.yaml`.

## License
Registry metadata/tooling is licensed under **PolyForm Noncommercial License 1.0.0** (`Copyright (c) 2026 Alrevion`) — see [LICENSE](LICENSE) and [COMMERCIAL-LICENSE.md](COMMERCIAL-LICENSE.md) (`team@alrevion.com`). Individual third-party plugins listed here retain the license declared in their own repository.
