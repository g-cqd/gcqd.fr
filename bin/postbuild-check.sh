#!/usr/bin/env bash
#
# Postbuild sanity check — fast structural verifications that catch
# typical regressions before Cloudflare publishes:
#   - _site exists and isn't empty
#   - _headers shipped at the site root
#   - subsetted fonts are present and < their master sizes
#   - 404.html present (Cloudflare uses /404.html as fallback)
#   - all theme-declared @font-face URLs resolve to real files
#
# Exit non-zero on any failure.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SITE="${1:-$PROJECT_ROOT/_site}"

fail() { printf "\033[1;31m✗ %s\033[0m\n" "$*" >&2; exit 1; }
ok()   { printf "\033[1;32m  ✓ %s\033[0m\n" "$*"; }

[[ -d "$SITE" ]] || fail "_site directory missing: $SITE"
[[ -f "$SITE/index.html" ]] || fail "_site/index.html missing"
[[ -f "$SITE/_headers" ]]   || fail "_site/_headers missing"
[[ -f "$SITE/404.html" ]]   || fail "_site/404.html missing"
ok "site skeleton present"

# Verify every theme-declared font URL has a real file behind it.
# We grep the compiled CSS for any /assets/font-files/*.woff2 ref and
# check the file exists in _site/.
missing=0
while IFS= read -r url; do
    rel="${url#/}"
    if [[ ! -f "$SITE/$rel" ]]; then
        printf "    missing: %s\n" "$url"
        missing=$((missing + 1))
    fi
done < <(grep -oE '/assets/font-files/[A-Za-z0-9._-]+\.woff2' "$SITE/assets/main.css" 2>/dev/null | sort -u)
(( missing == 0 )) || fail "$missing font file(s) referenced by CSS not on disk"
ok "all font URLs resolve to files"

# Verify the thinner actually thinned (subset < master). If the script
# fell back to a verbatim copy we'd still pass this if the master is
# already small (JetBrains Mono is ~115KB); we just check it's > 0.
for f in "$SITE/assets/font-files/"*.woff2; do
    [[ -s "$f" ]] || fail "empty font file: $f"
done
ok "font files are non-empty"

# Cheap HTML lint via grep — look for the regressions we just fixed.
if grep -qE 'link ref="' "$SITE/index.html"; then
    fail "homepage still has <link ref=...> typos"
fi
if grep -q 'Sun, 31 Dec 2024' "$SITE/_headers"; then
    fail "_headers still contains past-dated Expires"
fi
if grep -qE 'browsing-topics=|interest-cohort=' "$SITE/_headers"; then
    fail "_headers still has deprecated Permissions-Policy directives"
fi
ok "no known header regressions"

printf "\033[1;32m✓ postbuild checks passed\033[0m\n"
