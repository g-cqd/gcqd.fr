# Threat Model — gcqd.fr

## Inputs

| Input | Trust | Limit | Tests |
|---|---|---|---|
| Site Swift definitions (`Sources/Site/`) | Repo-controlled Swift 6.4 | Strict Swift 6 concurrency, warnings-as-errors, `AemiCSSLinter`, `WHATWGValidator`, `SiteAuditor` | `Site check` |
| Archived Markdown posts (`_posts/`) | Repo-controlled Markdown | Parsed by `AemiMarkdown`, resolved through `MarkdownMediaResolver`, zero inline `style=""` or raw `<script>` | `Site build` |
| GitHub snapshot (`_data/github.json`) | Build-time static JSON | Decoded into typed `GitHubRepo` structs, all text HTML-escaped | `Site build` |

## Trust boundaries

- **Public CV privacy boundary (`/cv`, `/fr/cv`):** Phone digits are obfuscated via CSS `::before`/`::after` hex escapes (`ObfuscatedText`); CI verifies zero raw digits appear in public HTML while ATS/plain-text/JSON exports retain the full number.
- **Static output (`dist/`) → Cloudflare Pages:** Zero client-side JavaScript beyond hashed Speculation Rules; strict CSP `_headers` with SHA-256 hashes for every `<style>` and `<script>` block.
