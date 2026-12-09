internal import Esperluette

@CSSTokens("article-head", "article-meta", "article-lede", "article-thumb")
enum ArticleClasses {}

enum ArticleStyles {
    private static var prose: CSSSelector { .class(SiteClasses.prose) }
    private static var fnRef: CSSSelector { .class(.preserved("fn-ref")) }
    private static var notes: CSSSelector { .class(.preserved("article-notes")) }
    private static var fig: CSSSelector { .class(.preserved("article-fig")) }

    static var sheet: AemiCSS.StyleSheet { headSheet + proseSheet + codeSheet + mediaAndNotesSheet }

    private static var headSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(ArticleClasses.articleHead)) {
                    .margin(.blockEnd, .var(ThemeVars.space6))
                        .descendant(.element("h1")) {
                            SiteTheme.displayTitleBlock(lineHeight: 1.08, weight: .semibold, blockMargin: .rem(0.75))
                        }
                }
                // Inline text, not flex: separators are non-breaking-space dots inside one text flow.
                .rule(.class(ArticleClasses.articleMeta)) {
                    SiteTheme.mutedSmall
                    CSSRuleItem.fontVariantNumeric(.tabularNums)
                }
                .rule(.class(ArticleClasses.articleLede)) {
                    .color(.var(ThemeVars.muted))
                        .fontSize(.rem(1.125))
                        .lineHeight(.unitless(1.45))
                        .maxWidth(.em(36))
                }
                .rule(.class(ArticleClasses.articleThumb)) {
                    .margin(.blockStart, .rem(1.25))
                        .width(.percent(100))
                        .height(.auto)
                        .borderRadius(.px(10))
                        .border(.px(1), .solid, .var(ThemeVars.rule))
                }
                .rule(.class(ArticleClasses.articleThumb)) { SiteTheme.squircleRadius(.px(14)) }
            }
        }
    }

    private static var proseSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(prose, preserved: true) {
                    .maxWidth(.rem(38))
                        .lineHeight(.unitless(1.65))
                        .child(.universal + .universal) { .margin(.blockStart, .rem(1)) }
                        .descendant(.element("strong")) { .color(.var(ThemeVars.fg)).fontWeight(.semibold) }
                        .descendant(.element("a")) { SiteTheme.inlineAccentLink }
                        .descendant(.element("h2")) {
                            .fontFamily(.var(ThemeVars.fontDisplay))
                                .fontSize(.rem(1.5))
                                .fontWeight(.semibold)
                                .letterSpacing(.em(-0.02))
                                .lineHeight(.unitless(1.2))
                                .marginBlock(.rem(2.5), .rem(0.75))
                        }
                        .descendant(.element("h3")) {
                            .fontSize(.rem(1.125))
                                .fontWeight(.semibold)
                                .lineHeight(.unitless(1.3))
                                .marginBlock(.rem(2), .rem(0.5))
                        }
                        .descendant(.element("blockquote")) {
                            .border(.inlineStart, .px(2), .solid, .var(ThemeVars.rule))
                                .padding(.inlineStart, .var(ThemeVars.space4))
                                .color(.var(ThemeVars.muted))
                        }
                        .descendant(.compound([.element("abbr"), .attr("title")])) {
                            .textDecoration(.underlineDotted(.var(ThemeVars.faint)))
                                .textUnderlineOffset(.em(0.2))
                                .cursor(.help)
                        }
                        .descendant(.not(.element("pre")) > .element("code")) {
                            .fontFamily(.var(ThemeVars.fontMono))
                                .fontSize(.em(0.87))
                                .background(.var(ThemeVars.surface2))
                                .border(.px(1), .solid, .var(ThemeVars.rule))
                                .borderRadius(.px(5))
                                .padding(.em(0.08), .em(0.35))
                        }
                        .descendant(.element("pre")) {
                            .margin(.zero)
                                .padding(.rem(1), .rem(1.25))
                                .overflow(.x, .auto)
                                .fontFamily(.var(ThemeVars.fontMono))
                                .fontSize(.rem(0.8125))
                                .lineHeight(.unitless(1.6))
                                .tabSize(4)
                        }
                }
                .rule(prose >> .element("p"), prose >> .element("li"), preserved: true) {
                    .color(.colorMix(in: .oklab, .var(ThemeVars.fg), 88, .var(ThemeVars.bg)))
                }
                .rule(prose >> .element("ul"), prose >> .element("ol"), preserved: true) {
                    .padding(.inlineStart, .em(1.35))
                }
                .rule(prose >> (.element("li") + .element("li")), preserved: true) {
                    .margin(.blockStart, .var(ThemeVars.space2))
                }
            }
        }
    }

    private static var codeSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(.preserved("code-block")), preserved: true) {
                    .position(.relative)
                        .background(.var(ThemeVars.surface))
                        .border(.px(1), .solid, .var(ThemeVars.rule))
                        .borderRadius(.px(10))
                        .overflow(.clip)
                        .margin(.block, .rem(1.5))
                }
                .rule(.class(.preserved("code-lang")), preserved: true) {
                    .position(.absolute)
                        .inset(.blockStart, .rem(0.55))
                        .inset(.inlineEnd, .rem(0.75))
                        .fontFamily(.var(ThemeVars.fontMono))
                        .fontSize(.rem(0.75))
                        .color(.var(ThemeVars.faint))
                        .pointerEvents(.none)
                }
                .rule(.class(.preserved("tok-kw")), preserved: true) {
                    .color(.lightDark(#cssColor("#9b2393"), #cssColor("#fc5fa3")))
                        .fontWeight(.medium)
                }
                .rule(.class(.preserved("tok-type")), preserved: true) {
                    .color(.lightDark(#cssColor("#1c464a"), #cssColor("#9ef1dd")))
                }
                .rule(.class(.preserved("tok-string")), preserved: true) {
                    .color(.lightDark(#cssColor("#c41a16"), #cssColor("#fc6a5d")))
                }
                .rule(.class(.preserved("tok-comment")), preserved: true) {
                    .color(.var(ThemeVars.muted))
                        .fontStyle(.italic)
                }
            }
        }
    }

    private static var mediaAndNotesSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(fig, preserved: true) {
                    .margin(.block, .var(ThemeVars.space6))
                        .descendant(.element("figcaption")) {
                            .textAlign(.center)
                                .fontSize(.rem(0.8125))
                                .color(.var(ThemeVars.muted))
                                .margin(.blockStart, .var(ThemeVars.space2))
                        }
                }
                .rule(fig >> .element("img"), fig >> .element("video"), preserved: true) {
                    .width(.min(.percent(100), .rem(34)))
                        .height(.auto)
                        .margin(.inline, .auto)
                        .borderRadius(.var(ThemeVars.radius))
                        .border(.px(1), .solid, .var(ThemeVars.rule))
                }
                .rule(fnRef, preserved: true) {
                    .fontSize(.em(0.72))
                        .lineHeight(.unitless(0))
                        .margin(.inlineStart, .em(0.1))
                }
                .rule((prose >> fnRef) >> .element("a"), preserved: true) {
                    CSSRuleItem.color(.var(ThemeVars.muted)).padding(.inline, .em(0.15))
                    SiteTheme.mutedHoverLink
                }
                .rule(notes, preserved: true) {
                    .margin(.blockStart, .rem(3))
                        .padding(.blockStart, .rem(1.25))
                        .border(.blockStart, .px(1), .solid, .var(ThemeVars.rule))
                        .fontSize(.rem(0.8125))
                        .color(.var(ThemeVars.muted))
                }
                .rule(notes >> .element("h2"), preserved: true) {
                    .fontSize(.rem(0.9375))
                        .marginBlock(.zero, .var(ThemeVars.space3))
                        .color(.var(ThemeVars.muted))
                        .fontWeight(.medium)
                }
                .rule(notes >> .element("ol"), preserved: true) {
                    .padding(.inlineStart, .em(1.4))
                        .color(.var(ThemeVars.muted))
                }
                .rule((notes >> .element("li")) >> .element("p"), preserved: true) {
                    .color(.var(ThemeVars.muted))
                        .lineHeight(.unitless(1.5))
                        .overflowWrap(.anywhere)
                }
                .rule(notes >> .class(.preserved("fn-back")), preserved: true) {
                    CSSRuleItem.color(.var(ThemeVars.faint)).margin(.inlineStart, .em(0.35))
                    SiteTheme.mutedHoverLink
                }
            }
        }
    }
}
