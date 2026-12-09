internal import Esperluette
internal import EsperluetteTheme
internal import Foundation

/// Site-specific CSS tokens & components for gcqd.fr extending `EsperluetteTheme`.
enum GCQDStyles {
    static let lede = StyleToken("lede")
    static let rows = StyleToken("rows")
    static let row = StyleToken("row")
    static let rowDesc = StyleToken("desc")
    static let rowMeta = StyleToken("meta")
    static let tag = StyleToken("tag")
    static let railWrap = StyleToken("rail-wrap")
    static let railHead = StyleToken("rail-head")
    static let card = StyleToken("card")
    static let cardOwner = StyleToken("owner")
    static let cardRepo = StyleToken("repo")
    static let cardAbout = StyleToken("about")
    static let cardFacts = StyleToken("facts")
    static let cardSpark = StyleToken("spark", preserveName: true)
    static let capsule = StyleToken("capsule")
    static let sectionNote = StyleToken("section-note")
    static let cvHead = StyleToken("cv-head")
    static let cvTitle = StyleToken("cv-title")
    static let cvContact = StyleToken("cv-contact")
    static let downloads = StyleToken("downloads")
    static let entry = StyleToken("entry")
    static let entryLine = StyleToken("line")
    static let entryOrg = StyleToken("org")
    static let entryWhen = StyleToken("when")
    static let entryMeta = StyleToken("meta-line")
    static let entryPoints = StyleToken("points")
    static let entryFocus = StyleToken("focus")
    static let entryTopics = StyleToken("topics")
    static let named = StyleToken("named")
    static let keyWord = StyleToken("k")
    static let valWord = StyleToken("v")
    static let articleHead = StyleToken("article-head")
    static let articleMeta = StyleToken("article-meta")
    static let articleThumb = StyleToken("article-thumb")
    static let archivedNote = StyleToken("archived-note")
    static let prose = StyleToken("prose", preserveName: true)
    static let sym = StyleToken("sym", preserveName: true)
    static let visuallyHidden = StyleToken("visually-hidden")

    static var rules: [CSSRule] {
        var list = ThemeTokens.baseStyleSheet.rules
        list.append(contentsOf: fontFaces)
        list.append(contentsOf: siteRules)
        return list
    }

    private static var fontFaces: [CSSRule] {
        [
            .atRule(header: "@font-face", body: #"font-family:"SF Pro Web";src:url("/assets/fonts/SFPro.woff2") format("woff2");font-weight:1 1000;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"SF Pro Web";src:url("/assets/fonts/SFPro-Italic.woff2") format("woff2");font-weight:1 1000;font-style:italic;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Web";src:url("/assets/fonts/InterVariable.woff2") format("woff2");font-weight:100 900;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Display Web";src:url("/assets/fonts/InterDisplay-Medium.woff2") format("woff2");font-weight:500;font-style:normal;font-display:swap"#)
        ]
    }

    private static var siteRules: [CSSRule] {
        [
            .selector(layer: .base, selector: "a", declarations: decl("color:inherit")),
            .selector(layer: .base, selector: "nav", declarations: decl("display:flex;gap:var(--space-3);font-size:0.8125rem;color:var(--muted)")),
            .selector(layer: .base, selector: "nav a", declarations: decl("text-decoration:none")),
            .selector(layer: .base, selector: "section + section", declarations: decl("margin-block-start:var(--space-6)")),
            .selector(layer: .base, selector: "section > h2", declarations: decl("font-size:0.9375rem;font-weight:400;color:var(--muted);padding-block:0.3rem")),
            .selector(layer: .base, selector: "ul[role=list]", declarations: decl("list-style:none;padding:0;margin:0")),
            .styled(layer: .overrides, token: ThemeTokens.brand, declarations: decl("font-weight:500;text-decoration:none")),
            .styled(layer: .overrides, token: lede, declarations: decl("color:var(--muted);max-width:34em;margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: railWrap, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: railHead, declarations: decl("display:flex;justify-content:space-between;align-items:baseline;gap:var(--space-4)")),
            .styled(layer: .overrides, token: railHead, suffix: " a", declarations: decl("font-size:0.8125rem;color:var(--muted);text-decoration:none")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, declarations: decl("display:flex;gap:var(--space-4);padding:0;margin:0;list-style:none")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, suffix: " > li", declarations: decl("flex:0 0 min(calc((var(--measure) - var(--space-4)) / 2),78vw);scroll-snap-align:start;display:flex")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, suffix: " > li:last-child", declarations: decl("scroll-snap-align:end")),
            .styled(layer: .overrides, token: card, declarations: decl("--pad:1rem;--capsule:4px;--capsule-gap:0.75rem;--hug:8px;--card-r:calc(var(--hug) + var(--capsule) / 2 + 1px);position:relative;flex:1;display:flex;flex-direction:column;gap:var(--space-2);min-height:12.5rem;padding:var(--pad) var(--pad) var(--hug);background:var(--surface);border:1px solid var(--rule);border-radius:var(--card-r);overflow:clip;text-decoration:none;color:inherit")),
            .styled(layer: .overrides, token: card, condition: .supports("(corner-shape: squircle)"), declarations: decl("corner-shape:superellipse(1.65);border-radius:calc(var(--card-r) * 1.28)")),
            .styled(layer: .overrides, token: cardOwner, declarations: decl("font-size:0.8125rem;color:var(--muted)")),
            .styled(layer: .overrides, token: cardRepo, declarations: decl("font-family:var(--font-display);font-weight:500;letter-spacing:-0.025em;font-size:1.55rem;line-height:1.05")),
            .styled(layer: .overrides, token: cardAbout, declarations: decl("color:var(--muted);font-size:0.8125rem;line-height:1.45")),
            .styled(layer: .overrides, token: cardFacts, declarations: decl("margin-block-start:auto;padding-block-start:var(--space-3);position:relative;z-index:1;display:flex;flex-wrap:wrap;align-items:baseline;gap:0.2rem 0.75rem;font-size:0.75rem;color:var(--muted);font-variant-numeric:tabular-nums")),
            .selector(layer: .overrides, selector: ".spark", requiredTokens: [card], declarations: decl("position:absolute;z-index:0;inset-inline:0;width:100%;inset-block-end:calc(var(--hug) + var(--capsule) + var(--capsule-gap) / 2);height:2.75rem;color:var(--rule);pointer-events:none;mask-image:linear-gradient(to bottom,#000 35%,transparent)")),
            .selector(layer: .overrides, selector: ".capsule", requiredTokens: [card], declarations: decl("display:block;width:calc(100% + 2 * (var(--pad) - var(--hug)));height:var(--capsule);margin-block-start:var(--capsule-gap);margin-inline:calc(var(--hug) - var(--pad));border-radius:999px;overflow:clip;flex:none")),
            .styled(layer: .overrides, token: row, declarations: decl("position:relative;display:grid;grid-template-columns:auto minmax(0,1fr) auto;align-items:baseline;column-gap:var(--space-2);padding-block:0.3rem")),
            .styled(layer: .overrides, token: row, suffix: " > a", declarations: decl("font-weight:500;text-decoration:none")),
            .styled(layer: .overrides, token: rowDesc, declarations: decl("color:var(--muted);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0")),
            .styled(layer: .overrides, token: rowMeta, declarations: decl("color:var(--muted);font-variant-numeric:tabular-nums;font-size:0.8125rem;white-space:nowrap")),
            .styled(layer: .overrides, token: tag, declarations: decl("font-size:0.75rem;color:var(--muted);border:1px solid var(--rule);padding:0 0.4em;border-radius:4px")),
            .styled(layer: .overrides, token: sectionNote, declarations: decl("font-size:0.8125rem;color:var(--muted);margin-block-start:var(--space-3)")),
            .styled(layer: .overrides, token: cvHead, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: cvHead, suffix: " h1", declarations: decl("font-family:var(--font-display);font-size:clamp(1.75rem,1.2rem + 2.4vw,2.75rem);letter-spacing:-0.025em;line-height:1.05")),
            .styled(layer: .overrides, token: cvTitle, declarations: decl("color:var(--muted);font-size:1.125rem;margin-block-start:0.25rem")),
            .styled(layer: .overrides, token: cvContact, declarations: decl("margin-block-start:var(--space-3);font-size:0.8125rem;color:var(--muted);list-style:none;padding:0;display:flex;flex-wrap:wrap;gap:0.2rem 0.85rem")),
            .styled(layer: .overrides, token: cvContact, suffix: " a", declarations: decl("text-decoration:none")),
            .styled(layer: .overrides, token: downloads, declarations: decl("display:flex;flex-wrap:wrap;gap:var(--space-2);margin-block-start:var(--space-4);font-size:0.8125rem")),
            .styled(layer: .overrides, token: downloads, suffix: " a", declarations: decl("text-decoration:none;border:1px solid var(--rule);border-radius:999px;padding:0.2rem 0.7rem;background:var(--surface)")),
            .styled(layer: .overrides, token: entry, suffix: " + .\(entry.name)", declarations: decl("margin-block-start:var(--space-5)")),
            .styled(layer: .overrides, token: entryLine, declarations: decl("display:grid;grid-template-columns:minmax(0,1fr) auto;column-gap:var(--space-4);align-items:baseline")),
            .styled(layer: .overrides, token: entryOrg, declarations: decl("font-weight:600;text-decoration:none")),
            .styled(layer: .overrides, token: entryWhen, declarations: decl("color:var(--muted);font-size:0.8125rem;font-variant-numeric:tabular-nums;white-space:nowrap")),
            .styled(layer: .overrides, token: entryMeta, declarations: decl("color:var(--muted);font-size:0.8125rem")),
            .styled(layer: .overrides, token: entryPoints, declarations: decl("margin:0.5rem 0 0;padding-inline-start:1em;color:color-mix(in oklab,var(--fg) 76%,var(--bg));font-size:0.875rem")),
            .styled(layer: .overrides, token: entryFocus, declarations: decl("margin-block-start:0.5rem;color:color-mix(in oklab,var(--fg) 76%,var(--bg));font-size:0.875rem")),
            .styled(layer: .overrides, token: entryTopics, declarations: decl("margin-block-start:0.25rem;color:var(--muted);font-size:0.875rem")),
            .styled(layer: .overrides, token: named, declarations: decl("display:grid;grid-template-columns:minmax(0,1fr) auto;column-gap:var(--space-4);align-items:baseline")),
            .styled(layer: .overrides, token: named, suffix: " + .\(named.name)", declarations: decl("margin-block-start:var(--space-2)")),
            .styled(layer: .overrides, token: keyWord, declarations: decl("font-weight:500;color:var(--fg);text-decoration:none")),
            .styled(layer: .overrides, token: valWord, declarations: decl("color:var(--muted)")),
            .styled(layer: .overrides, token: articleHead, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: articleMeta, declarations: decl("font-size:0.8125rem;color:var(--muted);display:flex;flex-wrap:wrap;gap:0.4rem;align-items:baseline")),
            .styled(layer: .overrides, token: articleHead, suffix: " h1", declarations: decl("font-family:var(--font-display);font-weight:600;font-size:clamp(1.75rem,1.2rem + 2.4vw,2.75rem);line-height:1.08;margin-block:0.75rem")),
            .styled(layer: .overrides, token: archivedNote, declarations: decl("font-size:0.8125rem;color:var(--muted);border-inline-start:2px solid var(--rule);padding-inline-start:0.75rem;margin-block:0.75rem 1rem")),
            .styled(layer: .overrides, token: articleThumb, declarations: decl("margin-block-start:1.25rem;width:100%;height:auto;border-radius:10px;border:1px solid var(--rule)")),
            .styled(layer: .overrides, token: prose, declarations: decl("max-width:38rem;line-height:1.65")),
            .selector(layer: .overrides, selector: ".prose > * + *", requiredTokens: [prose], declarations: decl("margin-block-start:1rem")),
            .selector(layer: .overrides, selector: ".prose h2", requiredTokens: [prose], declarations: decl("font-size:1.35rem;font-weight:600;margin-block:2.5rem 0.75rem")),
            .selector(layer: .overrides, selector: ".prose pre", requiredTokens: [prose], declarations: decl("margin:0;padding:1rem 1.25rem;overflow-x:auto;font-family:var(--font-mono);font-size:0.8125rem;line-height:1.6")),
            .selector(layer: .overrides, selector: ".code-block", requiredTokens: [prose], declarations: decl("position:relative;background:var(--surface);border:1px solid var(--rule);border-radius:10px;overflow:clip;margin-block:1.5rem")),
            .selector(layer: .overrides, selector: ".code-lang", requiredTokens: [prose], declarations: decl("position:absolute;inset-block-start:0.5rem;inset-inline-end:0.75rem;font-family:var(--font-mono);font-size:0.75rem;color:var(--muted)")),
            .selector(layer: .overrides, selector: ".tok-kw", requiredTokens: [prose], declarations: decl("color:light-dark(#9b2393,#fc5fa3);font-weight:500")),
            .selector(layer: .overrides, selector: ".tok-type", requiredTokens: [prose], declarations: decl("color:light-dark(#1c464a,#9ef1dd)")),
            .selector(layer: .overrides, selector: ".tok-string", requiredTokens: [prose], declarations: decl("color:light-dark(#c41a16,#fc6a5d)")),
            .selector(layer: .overrides, selector: ".tok-comment", requiredTokens: [prose], declarations: decl("color:var(--muted);font-style:italic")),
            .selector(layer: .overrides, selector: ".article-notes", requiredTokens: [prose], declarations: decl("margin-block-start:3rem;padding-block-start:1.25rem;border-block-start:1px solid var(--rule);font-size:0.8125rem;color:var(--muted)")),
            .selector(layer: .overrides, selector: ".sym", declarations: decl("display:inline-block;height:0.76em;width:auto;vertical-align:-0.06em;margin-inline-start:0.25em;flex:none")),
            .styled(layer: .overrides, token: visuallyHidden, declarations: decl("position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip-path:inset(50%);white-space:nowrap;border:0")),
            .styled(layer: .touch, token: ThemeTokens.masthead, condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("flex-wrap:wrap;row-gap:var(--space-2)")),
            .selector(layer: .touch, selector: "nav", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("flex-wrap:wrap;row-gap:0")),
            .selector(layer: .touch, selector: "nav a", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("min-block-size:44px;display:inline-flex;align-items:center")),
            .styled(layer: .touch, token: row, condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("min-block-size:44px;grid-template-columns:minmax(0,1fr) auto;row-gap:0.15rem;padding-block:0.6rem")),
            .styled(layer: .touch, token: row, suffix: " > a::after", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("content:\"\";position:absolute;inset:0")),
            .styled(layer: .touch, token: rowDesc, condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("grid-column:1 / -1;grid-row:2;white-space:normal;font-size:0.8125rem")),
            .styled(layer: .touch, token: rowMeta, condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("grid-column:2;grid-row:1")),
            .styled(layer: .touch, token: railHead, suffix: " a", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("min-block-size:44px;display:inline-flex;align-items:center")),
            .styled(layer: .touch, token: sectionNote, suffix: " a", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("min-block-size:44px;display:inline-flex;align-items:center")),
            .styled(layer: .touch, token: downloads, suffix: " a", condition: .media("(pointer: coarse), (max-width: 40rem)"), declarations: decl("min-block-size:44px;display:inline-flex;align-items:center")),
            .styled(layer: .print, token: downloads, condition: .media("print"), declarations: decl("display:none"))
        ]
    }

    private static func decl(_ raw: String) -> [CSSDeclaration] {
        var out: [CSSDeclaration] = []
        for part in raw.split(separator: ";") {
            guard let colon = part.firstIndex(of: ":") else { continue }
            out.append(CSSDeclaration(String(part[..<colon]), String(part[part.index(after: colon)...])))
        }
        return out
    }
}
