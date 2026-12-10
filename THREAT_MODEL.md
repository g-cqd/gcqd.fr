# Threat Model — gcqd.fr

## Inputs

| Input | Trust | Limit | Tests |
|---|---|---|---|
| Site Swift definitions (`Sources/Site/`) | Repo-controlled Swift 6.4 | Strict Swift 6 concurrency, warnings-as-errors, `AemiCSSLinter`, `W3CCSSValidator`, `WHATWGValidator`, `SiteAuditor` | `SiteTests` |
| Archived Markdown posts (`_posts/`) | Repo-controlled Markdown | Parsed by `AemiMarkdown`, resolved through `MarkdownMediaResolver`, zero inline `style=""` or raw `<script>` | `SiteTests` |
| GitHub snapshot (`_data/github.json`) & profile data | Build-time static JSON | Decoded into typed `GitHubRepo` structs, all text HTML-escaped, deterministic ranking & exclusion filter | `SiteTests` |

## Trust boundaries

- **Public `/about` & ATS `/cv/ats` exports:** All contact links (`mailto:`, `tel:`, social profiles) and CV exports (`cv.pdf`, `cv-ats.pdf`, `cv.txt`, `cv.json` in EN/FR) are generated deterministically from typed `cv.json` data and validated by `WHATWGValidator` and `SiteAuditor`.
- **Static output (`dist/`) → Cloudflare Pages:** Strict CSP `_headers` with `require-trusted-types-for 'script'` and SHA-256 hashes for every `<style>`, Speculation Rules, and progressive-enhancement LQIP reveal block; `/assets/*` served with `X-Robots-Tag: noindex` and `immutable` cache headers.
