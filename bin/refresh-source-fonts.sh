#!/usr/bin/env bash
#
# Refresh the master font files used by the build-time thinner.
#
# Pulls the latest SF Pro DMG straight from Apple's design CDN, mounts it,
# expands the PKG inside, locates the variable .ttf masters, and converts
# them to WOFF2 in the aemi theme's source-fonts/ directory.
#
# Also refreshes JetBrains Mono Variable from the upstream GitHub repo
# (no DMG mounting needed — straight WOFF2 download).
#
# **macOS-only** because we lean on `hdiutil`/`pkgutil` to open Apple's
# DMG and PKG. Cloudflare Pages does NOT run this; it consumes whatever
# the committed source-fonts/ already has. Run periodically (~quarterly)
# to refresh masters, commit, and push.
#
# Requires: macOS, python3 + fontTools[woff2] + brotli.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
THEME_DIR="${THEME_DIR:-$PROJECT_ROOT/../aemi-jekyll-theme}"
DEST_DIR="$THEME_DIR/source-fonts"

if [[ "$(uname)" != "Darwin" ]]; then
    echo "refresh-source-fonts: macOS-only (needs hdiutil/pkgutil)" >&2
    exit 1
fi
mkdir -p "$DEST_DIR"

WORK="$(mktemp -d -t aemi-fonts-refresh)"
trap 'rm -rf "$WORK"' EXIT

# ----- SF Pro -----
SFPRO_URL="https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg"
DMG="$WORK/SF-Pro.dmg"
MOUNT="$WORK/sf-pro-mount"

echo "▸ downloading SF Pro from Apple…"
curl -fsSL -o "$DMG" "$SFPRO_URL"

echo "▸ mounting DMG…"
mkdir -p "$MOUNT"
hdiutil attach -readonly -nobrowse -mountpoint "$MOUNT" "$DMG" >/dev/null

echo "▸ expanding PKG…"
PKG="$(find "$MOUNT" -name '*.pkg' | head -1)"
EXPAND="$WORK/expand"
pkgutil --expand-full "$PKG" "$EXPAND"

echo "▸ converting masters to WOFF2…"
# SF Pro DMG ships variable .ttf masters: SF-Pro.ttf and SF-Pro-Italic.ttf
# (older releases used SFNS / SFNSItalic — handle both).
for stem in SF-Pro SF-Pro-Italic SFNS SFNSItalic SFNS-Italic; do
    ttf="$(find "$EXPAND" -name "${stem}.ttf" -print -quit 2>/dev/null || true)"
    if [[ -n "$ttf" ]]; then
        case "$stem" in
            *Italic*) out="$DEST_DIR/SFPro-Italic.woff2" ;;
            *)        out="$DEST_DIR/SFPro.woff2" ;;
        esac
        echo "    $ttf -> $out"
        python3 -c "
from fontTools.ttLib import TTFont
f = TTFont('$ttf')
f.flavor = 'woff2'
f.save('$out')
"
    fi
done

hdiutil detach "$MOUNT" >/dev/null 2>&1 || true

# ----- JetBrains Mono -----
JBM_BASE="https://github.com/JetBrains/JetBrainsMono/raw/refs/heads/master/fonts/variable"
echo "▸ refreshing JetBrains Mono Variable from GitHub…"
curl -fsSL -o "$WORK/JetBrainsMono.ttf"        "$JBM_BASE/JetBrainsMono%5Bwght%5D.ttf"
curl -fsSL -o "$WORK/JetBrainsMono-Italic.ttf" "$JBM_BASE/JetBrainsMono-Italic%5Bwght%5D.ttf"
python3 -c "
from fontTools.ttLib import TTFont
for ttf, out in [
    ('$WORK/JetBrainsMono.ttf',        '$DEST_DIR/JetBrainsMono.woff2'),
    ('$WORK/JetBrainsMono-Italic.ttf', '$DEST_DIR/JetBrainsMono-Italic.woff2'),
]:
    f = TTFont(ttf)
    f.flavor = 'woff2'
    f.save(out)
    print(f'    {ttf} -> {out}')
"

echo
echo "▸ result:"
ls -lh "$DEST_DIR"/*.woff2
echo
echo "Next: cd $THEME_DIR && git add source-fonts && git commit -m 'Refresh source fonts'"
