#!/usr/bin/env bash
#
# Manual / CI build entry point for gcqd.fr.
#
# In normal flow this script is *optional* — the font-thinning plugin
# (_plugins/font_thinner.rb) runs the subset step automatically as part
# of `bundle exec jekyll build`, so Cloudflare Pages (and anyone else
# using the Jekyll default command) gets the full pipeline for free.
#
# This wrapper exists for two reasons:
#   1. Local debugging — surfaces every step explicitly with timestamps.
#   2. CI — pre-installs the Python deps in their own cacheable step
#      before Jekyll runs, so the plugin's pip install is a no-op.
#
# Steps:
#   1. bundle install
#   2. pip install --user -r requirements.txt   (pre-warms the plugin)
#   3. bundle exec jekyll build                 (plugin thins fonts)
#   4. bin/postbuild-check.sh                   (structural sanity)
#
# Exit non-zero on any step's failure.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

step() { printf "\n\033[1;34m▸ %s\033[0m\n" "$*"; }

step "bundle install"
bundle install --quiet

step "install Python font-subset deps"
python3 -m pip install --user --quiet --disable-pip-version-check -r "$PROJECT_ROOT/requirements.txt"

step "bundle exec jekyll build (plugin thins fonts automatically)"
JEKYLL_ENV="${JEKYLL_ENV:-production}" bundle exec jekyll build

step "postbuild sanity check"
"$SCRIPT_DIR/postbuild-check.sh"

printf "\n\033[1;32m✓ build complete: %s\033[0m\n" "$(du -sh _site | cut -f1)"
