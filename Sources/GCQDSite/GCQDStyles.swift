internal import Esperluette
internal import EsperluetteTheme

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
    static let mono = StyleToken("mono")
    static let cardSpark = StyleToken("spark", preserveName: true)
    static let capsule = StyleToken("capsule", preserveName: true)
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
    static let ats = StyleToken("ats")
    static let atsSub = StyleToken("ats-sub")
    static let atsContact = StyleToken("ats-contact")
    static let atsJob = StyleToken("ats-job")
    static let atsJobHead = StyleToken("ats-job-head")
    static let atsJobMeta = StyleToken("ats-job-meta")
    static let atsKV = StyleToken("ats-kv")
    static let articleHead = StyleToken("article-head")
    static let articleMeta = StyleToken("article-meta")
    static let articleLede = StyleToken("article-lede")
    static let articleThumb = StyleToken("article-thumb")
    static let prose = StyleToken("prose", preserveName: true)
    static let sym = StyleToken("sym", preserveName: true)
    static let visuallyHidden = StyleToken("visually-hidden")

    static var rules: [CSSRule] {
        var list = ThemeTokens.baseStyleSheet.rules
        list.append(contentsOf: fontFaces)
        list.append(contentsOf: baseRules)
        list.append(contentsOf: componentRules)
        list.append(contentsOf: cvAndArticleRules)
        list.append(contentsOf: touchAndPrintRules)
        return list
    }

    private static var fontFaces: [CSSRule] {
        [
            .atRule(header: "@font-face", body: #"font-family:"SF Pro Web";src:url("/assets/fonts/SFPro.woff2") format("woff2");font-weight:1 1000;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"SF Pro Web";src:url("/assets/fonts/SFPro-Italic.woff2") format("woff2");font-weight:1 1000;font-style:italic;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"SF Mono Web";src:url("/assets/fonts/SFMono.woff2") format("woff2");font-weight:1 1000;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"SF Mono Web";src:url("/assets/fonts/SFMono-Italic.woff2") format("woff2");font-weight:1 1000;font-style:italic;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Web";src:url("/assets/fonts/InterVariable.woff2") format("woff2");font-weight:100 900;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Web";src:url("/assets/fonts/InterVariable-Italic.woff2") format("woff2");font-weight:100 900;font-style:italic;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Display Web";src:url("/assets/fonts/InterDisplay-Medium.woff2") format("woff2");font-weight:500;font-style:normal;font-display:swap"#),
            .atRule(header: "@font-face", body: #"font-family:"Inter Display Web";src:url("/assets/fonts/InterDisplay-SemiBold.woff2") format("woff2");font-weight:600;font-style:normal;font-display:swap"#)
        ]
    }

    private static var baseRules: [CSSRule] {
        [
            .selector(layer: .tokens, selector: ":root", declarations: decl(#"--font-mono:ui-monospace,"SF Mono","SF Mono Web","Fragment Mono",Menlo,Consolas,monospace;--faint:light-dark(#a9a8a3,#5f5e5a);--surface-2:light-dark(#f3f2ef,#20201f);--track-small:0.012em;--radius:10px"#)),
            .selector(layer: .reset, selector: "img,svg", declarations: decl("display:block;max-width:100%")),
            .selector(layer: .base, selector: "body", declarations: decl("font-size-adjust:none;font-kerning:normal;font-synthesis:none;text-rendering:optimizeLegibility")),
            .selector(layer: .base, selector: ":focus-visible", declarations: decl("outline:2px solid var(--fg);outline-offset:3px;border-radius:3px")),
            .selector(layer: .base, selector: "h1,h2,h3", declarations: decl("font-weight:500;text-wrap:balance")),
            .selector(layer: .base, selector: "p", declarations: decl("text-wrap:pretty")),
            .selector(layer: .base, selector: "a", declarations: decl("color:inherit")),
            .selector(layer: .base, selector: "nav", declarations: decl("display:flex;gap:var(--space-3);font-size:0.8125rem;color:var(--muted)")),
            .selector(layer: .base, selector: "nav a", declarations: decl("text-decoration:none;transition:color 140ms ease")),
            .selector(layer: .base, selector: "nav a:hover", declarations: decl("color:var(--fg)")),
            .selector(layer: .base, selector: "nav a[aria-current]", declarations: decl("color:var(--fg)")),
            .selector(layer: .base, selector: "section + section", declarations: decl("margin-block-start:var(--space-6)")),
            .selector(layer: .base, selector: "section > h2", declarations: decl("font-size:0.9375rem;font-weight:400;color:var(--muted);padding-block:0.3rem")),
            .selector(layer: .base, selector: "ul[role=list]", declarations: decl("list-style:none;padding:0;margin:0"))
        ]
    }

    private static var componentRules: [CSSRule] {
        [
            .styled(layer: .overrides, token: ThemeTokens.brand, declarations: decl("font-weight:500;text-decoration:none")),
            .styled(layer: .overrides, token: lede, declarations: decl("color:var(--muted);max-width:34em;margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: lede, suffix: " a", declarations: decl("color:var(--fg);text-decoration-color:var(--faint);text-underline-offset:0.2em;transition:text-decoration-color 140ms ease")),
            .styled(layer: .overrides, token: lede, suffix: " a:hover", declarations: decl("text-decoration-color:var(--fg)")),
            .styled(layer: .overrides, token: railWrap, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: railHead, declarations: decl("display:flex;justify-content:space-between;align-items:baseline;gap:var(--space-4)")),
            .styled(layer: .overrides, token: railHead, suffix: " a", declarations: decl("font-size:0.8125rem;color:var(--muted);text-decoration:none;transition:color 140ms ease")),
            .styled(layer: .overrides, token: railHead, suffix: " a:hover", declarations: decl("color:var(--fg)")),
            .styled(layer: .overrides, token: ThemeTokens.rail, suffix: "::-webkit-scrollbar", declarations: decl("display:none")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, declarations: decl("display:flex;gap:var(--space-4);padding:0;margin:0;list-style:none")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, suffix: " > li", declarations: decl("flex:0 0 min(calc((var(--measure) - var(--space-4)) / 2),78vw);scroll-snap-align:start;display:flex")),
            .styled(layer: .overrides, token: ThemeTokens.railTrack, suffix: " > li:last-child", declarations: decl("scroll-snap-align:end")),
            .styled(layer: .overrides, token: card, declarations: decl("--pad:1rem;--capsule:4px;--capsule-gap:0.75rem;--hug:8px;--card-r:calc(var(--hug) + var(--capsule) / 2 + 1px);position:relative;flex:1;display:flex;flex-direction:column;gap:var(--space-2);min-height:12.5rem;padding:var(--pad) var(--pad) var(--hug);background:var(--surface);border:1px solid var(--rule);border-radius:var(--card-r);overflow:clip;text-decoration:none;color:inherit;transition:border-color 140ms ease")),
            .styled(layer: .overrides, token: card, suffix: ":hover", declarations: decl("border-color:var(--faint)")),
            .styled(layer: .overrides, token: card, suffix: " > :not(.spark)", declarations: decl("position:relative;z-index:1")),
            .styled(layer: .overrides, token: card, condition: .supports("(corner-shape: squircle)"), declarations: decl("corner-shape:squircle;corner-shape:superellipse(1.65);border-radius:calc(var(--card-r) * 1.28)")),
            .styled(layer: .overrides, token: cardOwner, declarations: decl("font-size:0.8125rem;letter-spacing:var(--track-small);color:var(--muted);line-height:1.2")),
            .styled(layer: .overrides, token: cardRepo, declarations: decl("font-family:var(--font-display);font-weight:500;letter-spacing:-0.025em;font-size:1.6rem;line-height:1.05;overflow-wrap:anywhere")),
            .styled(layer: .overrides, token: cardAbout, declarations: decl("color:var(--muted);font-size:0.8125rem;line-height:1.45")),
            .styled(layer: .overrides, token: cardFacts, declarations: decl("margin-block-start:auto;padding-block-start:var(--space-3);position:relative;z-index:1;display:flex;flex-wrap:wrap;align-items:baseline;gap:0.2rem 0.75rem;font-size:0.75rem;letter-spacing:var(--track-small);color:var(--muted);font-variant-numeric:tabular-nums")),
            .styled(layer: .overrides, token: cardFacts, suffix: " b", declarations: decl("color:var(--fg);font-weight:500")),
            .styled(layer: .overrides, token: mono, declarations: decl("font-family:var(--font-mono);font-size:0.92em;letter-spacing:0;font-variant-numeric:tabular-nums")),
            .selector(layer: .overrides, selector: ".spark", requiredTokens: [card], declarations: decl("position:absolute;z-index:0;inset-inline:0;width:100%;inset-block-end:calc(var(--hug) + var(--capsule) + var(--capsule-gap) / 2);height:2.75rem;color:var(--rule);pointer-events:none;mask-image:linear-gradient(to bottom,#000 35%,transparent)")),
            .selector(layer: .overrides, selector: ".capsule", requiredTokens: [card], declarations: decl("display:block;width:calc(100% + 2 * (var(--pad) - var(--hug)));height:var(--capsule);margin-block-start:var(--capsule-gap);margin-inline:calc(var(--hug) - var(--pad));border-radius:999px;overflow:clip;flex:none")),
            .styled(layer: .overrides, token: row, declarations: decl("position:relative;display:grid;grid-template-columns:auto minmax(0,1fr) auto;align-items:baseline;column-gap:var(--space-2);padding-block:0.3rem")),
            .styled(layer: .overrides, token: row, suffix: " > a", declarations: decl("font-weight:500;text-decoration:underline;text-decoration-color:transparent;text-underline-offset:0.2em;transition:text-decoration-color 140ms ease")),
            .styled(layer: .overrides, token: row, suffix: " > a:hover", declarations: decl("text-decoration-color:var(--faint)")),
            .styled(layer: .overrides, token: rowDesc, declarations: decl("color:var(--muted);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0")),
            .styled(layer: .overrides, token: rowMeta, declarations: decl("color:var(--muted);font-variant-numeric:tabular-nums;font-size:0.8125rem;letter-spacing:var(--track-small);white-space:nowrap")),
            .styled(layer: .overrides, token: tag, declarations: decl("font-size:0.75rem;color:var(--muted);border:1px solid var(--rule);padding:0 0.4em;border-radius:4px")),
            .styled(layer: .overrides, token: sectionNote, declarations: decl("font-size:0.8125rem;color:var(--muted);margin-block-start:var(--space-3)")),
            .styled(layer: .overrides, token: sectionNote, suffix: " a", declarations: decl("text-decoration:none;transition:color 140ms ease")),
            .styled(layer: .overrides, token: sectionNote, suffix: " a:hover", declarations: decl("color:var(--fg)")),
            .selector(layer: .overrides, selector: ".sym", declarations: decl("display:inline-block;height:0.76em;width:auto;vertical-align:-0.06em;margin-inline-start:0.22em;flex:none")),
            .styled(layer: .overrides, token: visuallyHidden, declarations: decl("position:absolute;width:1px;height:1px;padding:0;margin:-1px;overflow:hidden;clip-path:inset(50%);white-space:nowrap;border:0"))
        ]
    }

    private static var cvAndArticleRules: [CSSRule] {
        [
            .styled(layer: .overrides, token: cvHead, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: cvHead, suffix: " h1", declarations: decl("font-family:var(--font-display);font-size:clamp(1.75rem,1.2rem + 2.4vw,2.75rem);letter-spacing:-0.025em;line-height:1.05")),
            .styled(layer: .overrides, token: cvTitle, declarations: decl("color:var(--muted);font-size:1.125rem;margin-block-start:0.25rem;margin-block-end:var(--space-4)")),
            .styled(layer: .overrides, token: cvContact, declarations: decl("margin-block-start:var(--space-3);font-size:0.8125rem;color:var(--muted);list-style:none;padding:0;display:flex;flex-wrap:wrap")),
            .styled(layer: .overrides, token: cvContact, suffix: " li + li::before", declarations: decl("content:\"·\";padding-inline:0.4em;color:var(--faint)")),
            .styled(layer: .overrides, token: cvContact, suffix: " a", declarations: decl("text-decoration:none;transition:color 140ms ease")),
            .styled(layer: .overrides, token: cvContact, suffix: " a:hover", declarations: decl("color:var(--fg)")),
            .styled(layer: .overrides, token: downloads, declarations: decl("display:flex;flex-wrap:wrap;gap:var(--space-2);margin-block-start:var(--space-4);font-size:0.8125rem")),
            .styled(layer: .overrides, token: downloads, suffix: " a", declarations: decl("text-decoration:none;border:1px solid var(--rule);border-radius:999px;padding:0.15rem 0.65rem;background:var(--surface);transition:border-color 140ms ease")),
            .styled(layer: .overrides, token: downloads, suffix: " a:hover", declarations: decl("border-color:var(--faint)")),
            .styled(layer: .overrides, token: entry, suffix: " + .\(entry.name)", declarations: decl("margin-block-start:var(--space-5)")),
            .styled(layer: .overrides, token: entryLine, declarations: decl("display:grid;grid-template-columns:minmax(0,1fr) auto;column-gap:var(--space-4);align-items:baseline")),
            .styled(layer: .overrides, token: entryOrg, declarations: decl("font-weight:600;text-decoration:underline;text-decoration-color:transparent;text-underline-offset:0.2em;transition:text-decoration-color 140ms ease")),
            .styled(layer: .overrides, token: entryOrg, suffix: ":hover", declarations: decl("text-decoration-color:var(--faint)")),
            .styled(layer: .overrides, token: entryWhen, declarations: decl("color:var(--muted);font-size:0.8125rem;letter-spacing:var(--track-small);font-variant-numeric:tabular-nums;white-space:nowrap")),
            .styled(layer: .overrides, token: entryMeta, declarations: decl("color:var(--muted);font-size:0.8125rem;letter-spacing:var(--track-small)")),
            .styled(layer: .overrides, token: entryPoints, declarations: decl("margin:0.5rem 0 0;padding-inline-start:1em;color:color-mix(in oklab,var(--fg) 76%,var(--bg));font-size:0.875rem")),
            .styled(layer: .overrides, token: entryPoints, suffix: " li + li", declarations: decl("margin-block-start:0.15rem")),
            .styled(layer: .overrides, token: entryPoints, suffix: " li::marker", declarations: decl("content:\"–  \";color:var(--faint)")),
            .styled(layer: .overrides, token: entryFocus, declarations: decl("margin-block-start:0.5rem;color:color-mix(in oklab,var(--fg) 76%,var(--bg));font-size:0.875rem")),
            .styled(layer: .overrides, token: entryTopics, declarations: decl("margin-block-start:0.25rem;color:var(--muted);font-size:0.875rem")),
            .styled(layer: .overrides, token: named, declarations: decl("display:grid;grid-template-columns:minmax(0,1fr) auto;column-gap:var(--space-4);align-items:baseline")),
            .styled(layer: .overrides, token: named, suffix: " + .\(named.name)", declarations: decl("margin-block-start:var(--space-2)")),
            .styled(layer: .overrides, token: keyWord, declarations: decl("font-weight:500;color:var(--fg);text-decoration:underline;text-decoration-color:transparent;text-underline-offset:0.2em;transition:text-decoration-color 140ms ease")),
            .styled(layer: .overrides, token: keyWord, suffix: ":hover", declarations: decl("text-decoration-color:var(--faint)")),
            .styled(layer: .overrides, token: valWord, declarations: decl("color:var(--muted)")),
            .styled(layer: .overrides, token: ats, declarations: decl(#"font-family:"Helvetica Neue",Helvetica,Arial,sans-serif;font-variant-ligatures:none;font-size:0.9375rem;line-height:1.45;max-width:44rem"#)),
            .styled(layer: .overrides, token: ats, suffix: " h1", declarations: decl("font-family:inherit;font-size:1.5rem;font-weight:700;letter-spacing:0;line-height:1.15;margin:0")),
            .styled(layer: .overrides, token: atsSub, declarations: decl("color:var(--muted);margin-block-start:0.15rem")),
            .styled(layer: .overrides, token: atsContact, declarations: decl("font-size:0.8125rem;color:var(--muted);margin-block-start:0.4rem")),
            .styled(layer: .overrides, token: atsContact, suffix: " a", declarations: decl("text-decoration:none;transition:color 140ms ease")),
            .styled(layer: .overrides, token: atsContact, suffix: " a:hover", declarations: decl("color:var(--fg)")),
            .styled(layer: .overrides, token: ats, suffix: " h2", declarations: decl("font-family:inherit;font-size:0.75rem;font-weight:700;text-transform:uppercase;letter-spacing:0.06em;border-block-end:1px solid var(--rule);padding-block-end:0.2rem;margin-block:1.25rem 0.55rem;color:var(--fg)")),
            .styled(layer: .overrides, token: atsJob, suffix: " + .\(atsJob.name)", declarations: decl("margin-block-start:0.75rem")),
            .styled(layer: .overrides, token: atsJobHead, declarations: decl("display:flex;justify-content:space-between;align-items:baseline;gap:1rem")),
            .styled(layer: .overrides, token: atsJobHead, suffix: " span", declarations: decl("font-size:0.8125rem;color:var(--muted);white-space:nowrap")),
            .styled(layer: .overrides, token: atsJobMeta, declarations: decl("font-size:0.8125rem;color:var(--muted);margin-block-start:0.1rem")),
            .styled(layer: .overrides, token: ats, suffix: " ul", declarations: decl("margin:0.35rem 0 0;padding-inline-start:1.25rem")),
            .styled(layer: .overrides, token: ats, suffix: " li + li", declarations: decl("margin-block-start:0.15rem")),
            .styled(layer: .overrides, token: atsKV, suffix: " + .\(atsKV.name)", declarations: decl("margin-block-start:0.25rem")),
            .styled(layer: .overrides, token: articleHead, declarations: decl("margin-block-end:var(--space-6)")),
            .styled(layer: .overrides, token: articleMeta, declarations: decl("font-size:0.8125rem;color:var(--muted);font-variant-numeric:tabular-nums;display:flex;flex-wrap:wrap;gap:0.4rem;align-items:baseline")),
            .styled(layer: .overrides, token: articleHead, suffix: " h1", declarations: decl("font-family:var(--font-display);font-weight:600;letter-spacing:-0.025em;font-size:clamp(1.75rem,1.2rem + 2.4vw,2.75rem);line-height:1.08;margin-block:0.75rem")),
            .styled(layer: .overrides, token: articleLede, declarations: decl("color:var(--muted);font-size:1.125rem;line-height:1.45;max-width:36em")),
            .styled(layer: .overrides, token: articleThumb, declarations: decl("margin-block-start:1.25rem;width:100%;height:auto;border-radius:10px;border:1px solid var(--rule)")),
            .styled(layer: .overrides, token: articleThumb, condition: .supports("(corner-shape: squircle)"), declarations: decl("corner-shape:squircle;corner-shape:superellipse(1.65);border-radius:14px")),
            .styled(layer: .overrides, token: prose, declarations: decl("max-width:38rem;line-height:1.65")),
            .selector(layer: .overrides, selector: ".prose > * + *", requiredTokens: [prose], declarations: decl("margin-block-start:1rem")),
            .selector(layer: .overrides, selector: ".prose p,.prose li", requiredTokens: [prose], declarations: decl("color:color-mix(in oklab,var(--fg) 88%,var(--bg))")),
            .selector(layer: .overrides, selector: ".prose strong", requiredTokens: [prose], declarations: decl("color:var(--fg);font-weight:600")),
            .selector(layer: .overrides, selector: ".prose a", requiredTokens: [prose], declarations: decl("text-decoration-color:var(--faint);text-underline-offset:0.2em;transition:text-decoration-color 140ms ease")),
            .selector(layer: .overrides, selector: ".prose a:hover", requiredTokens: [prose], declarations: decl("text-decoration-color:var(--fg)")),
            .selector(layer: .overrides, selector: ".prose h2", requiredTokens: [prose], declarations: decl("font-family:var(--font-display);font-size:1.5rem;font-weight:600;letter-spacing:-0.02em;line-height:1.2;margin-block:2.5rem 0.75rem")),
            .selector(layer: .overrides, selector: ".prose h3", requiredTokens: [prose], declarations: decl("font-size:1.125rem;font-weight:600;line-height:1.3;margin-block:2rem 0.5rem")),
            .selector(layer: .overrides, selector: ".prose ul,.prose ol", requiredTokens: [prose], declarations: decl("padding-inline-start:1.35em")),
            .selector(layer: .overrides, selector: ".prose li + li", requiredTokens: [prose], declarations: decl("margin-block-start:var(--space-2)")),
            .selector(layer: .overrides, selector: ".prose blockquote", requiredTokens: [prose], declarations: decl("border-inline-start:2px solid var(--rule);padding-inline-start:var(--space-4);color:var(--muted)")),
            .selector(layer: .overrides, selector: ".prose abbr[title]", requiredTokens: [prose], declarations: decl("text-decoration:underline dotted var(--faint);text-underline-offset:0.2em;cursor:help")),
            .selector(layer: .overrides, selector: ".prose :not(pre) > code", requiredTokens: [prose], declarations: decl("font-family:var(--font-mono);font-size:0.87em;background:var(--surface-2);border:1px solid var(--rule);border-radius:5px;padding:0.08em 0.35em")),
            .selector(layer: .overrides, selector: ".prose pre", requiredTokens: [prose], declarations: decl("margin:0;padding:1rem 1.25rem;overflow-x:auto;font-family:var(--font-mono);font-size:0.8125rem;line-height:1.6;tab-size:4")),
            .selector(layer: .overrides, selector: ".code-block", requiredTokens: [prose], declarations: decl("position:relative;background:var(--surface);border:1px solid var(--rule);border-radius:10px;overflow:clip;margin-block:1.5rem")),
            .selector(layer: .overrides, selector: ".code-lang", requiredTokens: [prose], declarations: decl("position:absolute;inset-block-start:0.55rem;inset-inline-end:0.75rem;font-family:var(--font-mono);font-size:0.75rem;color:var(--faint);pointer-events:none")),
            .selector(layer: .overrides, selector: ".tok-kw", requiredTokens: [prose], declarations: decl("color:light-dark(#9b2393,#fc5fa3);font-weight:500")),
            .selector(layer: .overrides, selector: ".tok-type", requiredTokens: [prose], declarations: decl("color:light-dark(#1c464a,#9ef1dd)")),
            .selector(layer: .overrides, selector: ".tok-string", requiredTokens: [prose], declarations: decl("color:light-dark(#c41a16,#fc6a5d)")),
            .selector(layer: .overrides, selector: ".tok-comment", requiredTokens: [prose], declarations: decl("color:var(--muted);font-style:italic")),
            .selector(layer: .overrides, selector: ".article-fig", requiredTokens: [prose], declarations: decl("margin-block:var(--space-6)")),
            .selector(layer: .overrides, selector: ".article-fig img,.article-fig video", requiredTokens: [prose], declarations: decl("width:min(100%,34rem);height:auto;margin-inline:auto;border-radius:var(--radius);border:1px solid var(--rule)")),
            .selector(layer: .overrides, selector: ".article-fig figcaption", requiredTokens: [prose], declarations: decl("text-align:center;font-size:0.8125rem;color:var(--muted);margin-block-start:var(--space-2)")),
            .selector(layer: .overrides, selector: ".fn-ref", requiredTokens: [prose], declarations: decl("font-size:0.72em;line-height:0;margin-inline-start:0.1em")),
            .selector(layer: .overrides, selector: ".prose .fn-ref a", requiredTokens: [prose], declarations: decl("text-decoration:none;color:var(--muted);padding-inline:0.15em;transition:color 140ms ease")),
            .selector(layer: .overrides, selector: ".prose .fn-ref a:hover,.article-notes .fn-back:hover", requiredTokens: [prose], declarations: decl("color:var(--fg)")),
            .selector(layer: .overrides, selector: ".article-notes", requiredTokens: [prose], declarations: decl("margin-block-start:3rem;padding-block-start:1.25rem;border-block-start:1px solid var(--rule);font-size:0.8125rem;color:var(--muted)")),
            .selector(layer: .overrides, selector: ".article-notes h2", requiredTokens: [prose], declarations: decl("font-size:0.9375rem;margin-block:0 var(--space-3);color:var(--muted);font-weight:500")),
            .selector(layer: .overrides, selector: ".article-notes ol", requiredTokens: [prose], declarations: decl("padding-inline-start:1.4em;color:var(--muted)")),
            .selector(layer: .overrides, selector: ".article-notes li p", requiredTokens: [prose], declarations: decl("color:var(--muted);line-height:1.5;overflow-wrap:anywhere")),
            .selector(layer: .overrides, selector: ".article-notes .fn-back", requiredTokens: [prose], declarations: decl("text-decoration:none;color:var(--faint);margin-inline-start:0.35em;transition:color 140ms ease"))
        ]
    }

    private static var touchAndPrintRules: [CSSRule] {
        let touch = CSSCondition.media("screen and (pointer: coarse), screen and (max-width: 40rem)")
        return [
            .styled(layer: .touch, token: ThemeTokens.page, condition: touch, declarations: decl("padding-block:var(--space-5) var(--space-7)")),
            .styled(layer: .touch, token: ThemeTokens.masthead, condition: touch, declarations: decl("align-items:center;flex-wrap:wrap;column-gap:var(--space-3);row-gap:0.25rem")),
            .styled(layer: .touch, token: ThemeTokens.brand, condition: touch, declarations: decl("display:inline-flex;align-items:center;min-block-size:44px;margin-block:-10px;white-space:nowrap")),
            .selector(layer: .touch, selector: "nav", condition: touch, declarations: decl("gap:0;flex-wrap:wrap;margin-inline:-0.45rem")),
            .selector(layer: .touch, selector: "nav a", condition: touch, declarations: decl("display:inline-flex;align-items:center;justify-content:center;min-block-size:44px;min-inline-size:44px;padding-inline:0.45rem;margin-block:-10px;white-space:nowrap")),
            .styled(layer: .touch, token: ThemeTokens.railTrack, suffix: " > li", condition: touch, declarations: decl("flex-basis:min(21rem,calc(100vw - 2 * var(--gutter) - 2.5rem))")),
            .styled(layer: .touch, token: row, condition: touch, declarations: decl("min-block-size:44px;align-content:center;grid-template-columns:minmax(0,1fr) auto;row-gap:0.1rem;padding-block:0.6rem")),
            .styled(layer: .touch, token: row, suffix: " + .\(row.name)", condition: touch, declarations: decl("border-block-start:1px solid var(--rule)")),
            .styled(layer: .touch, token: row, suffix: " > a::after", condition: touch, declarations: decl("content:\"\";position:absolute;inset:0")),
            .styled(layer: .touch, token: rowDesc, condition: touch, declarations: decl("grid-column:1 / -1;grid-row:2;white-space:normal;overflow:visible;text-overflow:clip;font-size:0.875rem")),
            .styled(layer: .touch, token: rowMeta, condition: touch, declarations: decl("grid-column:2;grid-row:1")),
            .styled(layer: .touch, token: railHead, suffix: " a", condition: touch, declarations: decl("display:inline-flex;align-items:center;min-block-size:44px;margin-block:-10px")),
            .styled(layer: .touch, token: sectionNote, suffix: " a", condition: touch, declarations: decl("display:inline-flex;align-items:center;min-block-size:44px;margin-block:-10px")),
            .styled(layer: .touch, token: downloads, suffix: " a", condition: touch, declarations: decl("display:inline-flex;align-items:center;min-block-size:44px;padding-inline:1rem")),
            .styled(layer: .touch, token: cvContact, condition: touch, declarations: decl("display:grid;grid-template-columns:repeat(auto-fit,minmax(10.5rem,1fr));column-gap:var(--space-3)")),
            .styled(layer: .touch, token: cvContact, suffix: " li + li::before", condition: touch, declarations: decl("content:none")),
            .styled(layer: .touch, token: cvContact, suffix: " li", condition: touch, declarations: decl("border-block-start:1px solid var(--rule)")),
            .styled(layer: .touch, token: cvContact, suffix: " a", condition: touch, declarations: decl("display:flex;align-items:center;min-block-size:44px;color:var(--fg)")),
            .styled(layer: .touch, token: entryLine, condition: touch, declarations: decl("grid-template-columns:1fr")),
            .styled(layer: .touch, token: entryWhen, condition: touch, declarations: decl("order:-1;font-size:0.8125rem")),
            .styled(layer: .touch, token: named, condition: touch, declarations: decl("position:relative;min-block-size:44px;align-content:center;padding-block:0.6rem")),
            .styled(layer: .touch, token: named, suffix: " + .\(named.name)", condition: touch, declarations: decl("border-block-start:1px solid var(--rule);margin-block-start:0")),
            .atRule(header: "@page", body: "size:A4;margin:13mm 14mm 13mm"),
            .selector(layer: .print, selector: ":root", condition: .media("print"), declarations: decl("color-scheme:light;--bg:#ffffff;--surface:#ffffff;--fg:#111111;--muted:#525252;--faint:#888888;--rule:#d8d8d5")),
            .selector(layer: .print, selector: "html,body", condition: .media("print"), declarations: decl("background:#fff;color:#111;font-size:9.25pt;line-height:1.4")),
            .styled(layer: .print, token: ThemeTokens.masthead, condition: .media("print"), declarations: decl("display:none")),
            .styled(layer: .print, token: downloads, condition: .media("print"), declarations: decl("display:none")),
            .styled(layer: .print, token: ThemeTokens.page, condition: .media("print"), declarations: decl("width:auto;max-width:none;padding:0;margin:0;container-type:normal")),
            .styled(layer: .print, token: cvHead, condition: .media("print"), declarations: decl("margin-block-end:0.9rem")),
            .styled(layer: .print, token: cvHead, suffix: " h1", condition: .media("print"), declarations: decl("font-size:18pt")),
            .styled(layer: .print, token: cvTitle, condition: .media("print"), declarations: decl("font-size:10pt;margin-block-end:0.4rem")),
            .styled(layer: .print, token: cvContact, condition: .media("print"), declarations: decl("margin-block-start:0.4rem;font-size:8.25pt")),
            .selector(layer: .print, selector: "section + section", condition: .media("print"), declarations: decl("margin-block-start:0.85rem")),
            .styled(layer: .print, token: ThemeTokens.ledger, condition: .media("print"), declarations: decl("display:block;clear:both")),
            .styled(layer: .print, token: ThemeTokens.ledger, suffix: " > h2", condition: .media("print"), declarations: decl("float:left;width:6.4rem;font-size:8.25pt;padding-block:0.1rem;break-after:avoid")),
            .styled(layer: .print, token: ThemeTokens.ledger, suffix: " > :not(h2)", condition: .media("print"), declarations: decl("margin-inline-start:7.2rem")),
            .styled(layer: .print, token: ThemeTokens.ledger, suffix: "::after", condition: .media("print"), declarations: decl("content:\"\";display:block;clear:both")),
            .styled(layer: .print, token: entry, suffix: " + .\(entry.name)", condition: .media("print"), declarations: decl("margin-block-start:0.55rem")),
            .styled(layer: .print, token: entry, condition: .media("print"), declarations: decl("break-inside:avoid")),
            .styled(layer: .print, token: entryPoints, condition: .media("print"), declarations: decl("margin-block-start:0.25rem;font-size:8.5pt")),
            .styled(layer: .print, token: entryFocus, condition: .media("print"), declarations: decl("margin-block-start:0.25rem;font-size:8.5pt")),
            .styled(layer: .print, token: entryTopics, condition: .media("print"), declarations: decl("margin-block-start:0.15rem;font-size:8.25pt")),
            .styled(layer: .print, token: named, suffix: " + .\(named.name)", condition: .media("print"), declarations: decl("margin-block-start:0.22rem")),
            .styled(layer: .print, token: ats, condition: .media("print"), declarations: decl("max-width:none;font-size:9.25pt;line-height:1.38")),
            .styled(layer: .print, token: ats, suffix: " h1", condition: .media("print"), declarations: decl("font-size:16pt")),
            .styled(layer: .print, token: ats, suffix: " h2", condition: .media("print"), declarations: decl("margin-block:0.85rem 0.35rem;font-size:8pt;break-after:avoid")),
            .styled(layer: .print, token: atsJob, condition: .media("print"), declarations: decl("break-inside:avoid")),
            .styled(layer: .print, token: atsJob, suffix: " + .\(atsJob.name)", condition: .media("print"), declarations: decl("margin-block-start:0.45rem")),
            .styled(layer: .print, token: ats, suffix: " ul", condition: .media("print"), declarations: decl("margin-block-start:0.2rem")),
            .styled(layer: .print, token: row, suffix: " > a::after", condition: .media("print"), declarations: decl("content:none"))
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
