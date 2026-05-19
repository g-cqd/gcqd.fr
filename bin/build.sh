#!/usr/bin/env bash
#
# Cloudflare Pages / local production build for gcqd.fr.
#
# Steps (in order):
#   1. `bundle install`            — Jekyll + theme + plugins (cached by CF Pages).
#   2. `bundle exec jekyll build`  — emits _site/.
#   3. Install fontTools+brotli    — Python deps for the thinner.
#   4. `bin/subset-fonts.py`       — subset SF Pro + JetBrains Mono into _site/
#                                    based on the actual chars rendered.
#   5. `bin/postbuild-check.sh`    — sanity-check the output (404 file presence,
#                                    _headers shipped, fonts present).
#
# Exit non-zero on any step's failure so Cloudflare's build aborts.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

step() { printf "\n\033[1;34m▸ %s\033[0m\n" "$*"; }

step "bundle install"
bundle install --quiet

step "bundle exec jekyll build"
JEKYLL_ENV="${JEKYLL_ENV:-production}" bundle exec jekyll build

step "install Python font-subset deps"
# Use --user so we don't need root on Cloudflare's build container.
# `--quiet` silences pip's regular noise but errors still bubble up.
python3 -m pip install --user --quiet --disable-pip-version-check -r "$PROJECT_ROOT/requirements.txt"

step "thin SF Pro + JetBrains Mono into _site/assets/font-files/"
python3 "$SCRIPT_DIR/subset-fonts.py" --site "$PROJECT_ROOT/_site"

step "postbuild sanity check"
"$SCRIPT_DIR/postbuild-check.sh"

printf "\n\033[1;32m✓ build complete: %s\033[0m\n" "$(du -sh _site | cut -f1)"
