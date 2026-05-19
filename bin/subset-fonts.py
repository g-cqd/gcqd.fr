#!/usr/bin/env python3
"""
Build-time font *thinning* (subsetting) for the gcqd.fr Jekyll site.

Reads master variable WOFF2 files from the aemi theme's `source-fonts/`
directory, extracts the unique Unicode codepoints actually used in the
generated `_site/` (HTML + CSS + SVG + XML), and writes each thinned font
to `_site/assets/font-files/<name>.woff2`.

Goals
-----
1. Always *thin*: every build produces a subset with only the glyphs the
   site ships, plus a small ASCII + typographic baseline. Variable axes
   (wght, wdth, opsz, ital, YAXS) are preserved so the cascade still
   gets the full weight/width range it asks for.
2. Make the per-codepoint extraction cheap: the build is a tight loop
   over HTML files and a `set()` of `ord(ch)`. No worker pool — Jekyll
   is single-shot and Cloudflare Pages run-to-completion.
3. Keep SF Symbol PUA codepoints intact: any `\\uF8FF…\\u10FFFD` glyph the
   theme injected via `{% include symbol.html %}` lands in HTML output,
   so the same extraction pass that finds normal Latin glyphs also
   keeps the symbols. (No symbol allowlist needed.)
4. Cross-platform: pure Python 3.10+ + `fonttools[woff2]` + `brotli`.
   No `hdiutil`, no `pkgutil`. The full SF Pro DMG refresh that brings
   fresh masters from Apple lives in `bin/refresh-source-fonts.sh`
   (macOS-only).

CLI
---
    bin/subset-fonts.py                  # subset _site/ from sibling/bundle theme
    bin/subset-fonts.py --site _site --theme ../aemi-jekyll-theme
    bin/subset-fonts.py --keep-everything   # debug: copy masters verbatim
"""
from __future__ import annotations

import argparse
import subprocess
import sys
import shutil
import time
from pathlib import Path

try:
    from fontTools.subset import Options, Subsetter, load_font, save_font
except ImportError:
    sys.stderr.write(
        "subset-fonts: fontTools is required.\n"
        "  Install with: python3 -m pip install --user fonttools brotli\n"
    )
    sys.exit(2)


HERE = Path(__file__).resolve().parent
SITE_ROOT = HERE.parent

# Master -> published filename. The published name must match what
# the theme's @font-face declarations and head.html preload point at.
FONTS = (
    {"out": "SFPro.woff2",                "src": "SFPro.woff2"},
    {"out": "SFPro-Italic.woff2",         "src": "SFPro-Italic.woff2"},
    {"out": "JetBrainsMono.woff2",        "src": "JetBrainsMono.woff2"},
    {"out": "JetBrainsMono-Italic.woff2", "src": "JetBrainsMono-Italic.woff2"},
)

# Always-keep set: printable ASCII + non-breaking space + smart quotes,
# dashes, ellipsis, bullet, common typographic, and the diacritics seen
# on the site so adding a stray accented character later doesn't force
# the user to rebuild & re-deploy.
_ASCII = set(range(0x20, 0x7F))
_TYPO = {0xA0, 0x00A9, 0x00AE, 0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2026, 0x2122, 0x00AB, 0x00BB}
_FR_DIACRITICS = {ord(c) for c in "àâäçèéêëîïôöùûüÿœæÀÂÄÇÈÉÊËÎÏÔÖÙÛÜŸŒÆ"}
ALWAYS_KEEP = _ASCII | _TYPO | _FR_DIACRITICS


def find_theme_dir(override: Path | None) -> Path:
    if override is not None:
        return override.resolve()
    # Preferred: ask bundler where the gem lives.
    try:
        out = subprocess.check_output(
            ["bundle", "show", "aemi"], cwd=SITE_ROOT, stderr=subprocess.PIPE
        )
        return Path(out.decode().strip())
    except (subprocess.CalledProcessError, FileNotFoundError):
        pass
    # Fallback: sibling checkout, useful for local dev without bundler.
    sibling = SITE_ROOT.parent / "aemi-jekyll-theme"
    if sibling.is_dir():
        return sibling.resolve()
    raise SystemExit("subset-fonts: cannot locate aemi theme (tried `bundle show aemi` and sibling checkout)")


def extract_codepoints(site_dir: Path) -> set[int]:
    """Walk _site/ and gather every unique codepoint that appears in
    user-facing text. We deliberately keep this dumb: any character that
    *appears* in the byte stream of an HTML/CSS/SVG/XML file is kept,
    which covers normal text, CSS `content:` values, inline SVG, and
    SF Symbol PUA glyphs injected via the symbol include."""
    codepoints: set[int] = set()
    extensions = ("*.html", "*.css", "*.svg", "*.xml")
    for pattern in extensions:
        for path in site_dir.rglob(pattern):
            try:
                text = path.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            codepoints.update(ord(ch) for ch in text)
    return codepoints


def make_options(*, flavor: str = "woff2") -> Options:
    """Aggressive thinning configuration. Adapted from apple-docs
    pyftsubset-pool patterns — keep layout/variable info, drop legacy
    bitmap/svg tables, ensure brotli compression."""
    opts = Options()
    opts.flavor = flavor                          # WOFF2 / brotli output
    opts.with_zopfli = False                       # already brotli; zopfli is for WOFF1
    opts.layout_features = ["*"]                   # keep GSUB/GPOS features (kern, calt, dlig, …)
    opts.name_IDs = ["*"]                          # keep all naming records (family + style + version)
    opts.name_legacy = True
    opts.name_languages = ["*"]
    opts.glyph_names = False                       # binary serialization, no Postscript names needed
    opts.legacy_kern = False                       # ditch the old non-GPOS kern table
    opts.symbol_cmap = False
    opts.notdef_outline = True                     # keep .notdef so missing glyphs render visibly
    opts.recommended_glyphs = True                 # .null, CR
    opts.recalc_bounds = True
    opts.recalc_timestamp = False                  # determinism: don't bake build time into the font
    opts.canonical_order = True                    # deterministic glyph order
    opts.hinting = True                            # keep hinting; modern macOS/Linux antialiasing benefits
    opts.desubroutinize = False                    # CFF tweak; not relevant for our TrueType-outlined sources
    opts.passthrough_tables = False
    opts.drop_tables = [                           # tables we never need on the web
        "EBLC", "EBDT", "EBSC",                    # bitmap embedding
        "Silf", "Glat", "Gloc", "Feat", "Sill",    # Graphite (Linux only)
        "FFTM",                                    # FontForge timestamp
        "PfEd",                                    # FontForge private
        "TSI0", "TSI1", "TSI2", "TSI3", "TSI5",    # TrueType inspector hints (huge in SF Pro!)
    ]
    return opts


def thin(src: Path, dst: Path, codepoints: set[int]) -> tuple[int, int]:
    """Subset one font; returns (input_size, output_size). Variable
    axes are preserved via `fontTools.subset`'s default behaviour when
    `layout_features = ['*']` and `drop_tables` excludes `fvar`/`HVAR`."""
    opts = make_options(flavor="woff2")
    font = load_font(str(src), opts, lazy=False, dontLoadGlyphNames=False)
    subsetter = Subsetter(options=opts)
    subsetter.populate(unicodes=sorted(codepoints))
    subsetter.subset(font)
    save_font(font, str(dst), opts)
    font.close()
    return src.stat().st_size, dst.stat().st_size


def main() -> int:
    parser = argparse.ArgumentParser(description="Thin master fonts to actually-used codepoints (build-time subsetter).")
    parser.add_argument("--site", type=Path, default=SITE_ROOT / "_site", help="Path to the built _site directory")
    parser.add_argument("--theme", type=Path, default=None, help="Path to the aemi theme (auto-discovered)")
    parser.add_argument("--out", type=Path, default=None, help="Override output directory (defaults to <site>/assets/font-files)")
    parser.add_argument("--keep-everything", action="store_true", help="Skip subsetting; copy masters verbatim (debug)")
    parser.add_argument("--quiet", "-q", action="store_true", help="Suppress per-font lines")
    args = parser.parse_args()

    site_dir: Path = args.site.resolve()
    if not site_dir.is_dir():
        sys.stderr.write(f"subset-fonts: site dir not found: {site_dir}\n")
        return 1

    theme_dir = find_theme_dir(args.theme)
    source_dir = theme_dir / "source-fonts"
    if not source_dir.is_dir():
        sys.stderr.write(f"subset-fonts: source-fonts/ not found in theme: {source_dir}\n")
        return 1

    out_dir: Path = (args.out or site_dir / "assets" / "font-files").resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    codepoints = ALWAYS_KEEP | extract_codepoints(site_dir)
    print(f"subset-fonts: scanned {site_dir} -> {len(codepoints)} unique codepoints (incl. {len(ALWAYS_KEEP)} baseline)")

    total_in = total_out = 0
    for entry in FONTS:
        src = source_dir / entry["src"]
        dst = out_dir / entry["out"]
        if not src.exists():
            print(f"  skip   {entry['out']:<28} source missing ({src})")
            continue
        if args.keep_everything:
            shutil.copyfile(src, dst)
            sz = dst.stat().st_size
            total_in += sz
            total_out += sz
            if not args.quiet:
                print(f"  copy   {entry['out']:<28} {sz:>10,} B (no subset, debug)")
            continue
        try:
            t0 = time.perf_counter()
            in_size, out_size = thin(src, dst, codepoints)
            dt_ms = (time.perf_counter() - t0) * 1000
            ratio = (1 - out_size / in_size) * 100 if in_size else 0
            total_in += in_size
            total_out += out_size
            if not args.quiet:
                print(f"  thin   {entry['out']:<28} {in_size:>10,} -> {out_size:>8,} B  (-{ratio:5.1f}%, {dt_ms:5.0f} ms)")
        except Exception as exc:
            sys.stderr.write(f"subset-fonts: failed to thin {entry['src']}: {exc}\n")
            shutil.copyfile(src, dst)  # graceful: ship master so the site still renders
            sz = dst.stat().st_size
            total_in += sz
            total_out += sz

    if total_in > 0:
        saving = (1 - total_out / total_in) * 100
        print(f"subset-fonts: total {total_in:,} -> {total_out:,} B ({saving:.1f}% saved)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
