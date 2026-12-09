internal import Esperluette

enum TouchPrintStyles {
    private static var touchQuery: CSSMediaQuery { .screen && .pointerCoarse || (.screen && .maxWidth(.rem(40))) }

    private static var touchInlineLink: CSSRuleItem {
        CSSRuleItem.display(.inlineFlex)
            .alignItems(.center)
            .minSize(.block, .px(44))
            .margin(.block, .px(-10))
    }

    private static func printAvoidBreak(sibling: CSSClass, gap: CSSLength) -> CSSRuleItem {
        CSSRuleItem.breakInside(.avoid)
            .adjacentSibling(.class(sibling)) { .margin(.blockStart, gap) }
    }

    private static var printPalette: [(CSSVariable<CSSColor>, CSSColor)] {
        [
            (ThemeVars.bg, #cssColor("#ffffff")),
            (ThemeVars.surface, #cssColor("#ffffff")),
            (ThemeVars.fg, #cssColor("#111111")),
            (ThemeVars.muted, #cssColor("#525252")),
            (ThemeVars.faint, #cssColor("#888888")),
            (ThemeVars.rule, #cssColor("#d8d8d5"))
        ]
    }

    private static var printRootRule: CSSRuleItem {
        printPalette.reduce(CSSRuleItem.colorScheme(.light)) { acc, pair in acc.set(pair.0, pair.1) }
    }

    static var sheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.touch) {
                .media(touchQuery) {
                    .rule(.class(ThemeClasses.page)) { .paddingBlock(.zero, .var(ThemeVars.space7)) }
                        .rule(.class(ProgressiveBlur.mastheadInner)) {
                            SiteTheme.flexWrapCenter(gapBlock: .rem(0.25), gapInline: .var(ThemeVars.space3))
                        }
                        .rule(.class(ThemeClasses.brand)) {
                            touchInlineLink
                            CSSRuleItem.whiteSpace(.nowrap)
                        }
                        .rule(.element("nav")) {
                            .gap(.zero)
                                .flexWrap(.wrap)
                                .margin(.inline, .rem(-0.45))
                                .descendant(.element("a")) {
                                    touchInlineLink
                                    CSSRuleItem.justifyContent(.center)
                                        .minSize(.inline, .px(44))
                                        .padding(.inline, .rem(0.45))
                                        .whiteSpace(.nowrap)
                                }
                        }
                        .rule(.class(ThemeClasses.railTrack) > .element("li")) {
                            .flexBasis(.min(.rem(21), .calc(.vw(100) - 2 * .var(ThemeVars.gutter) - .rem(2.5))))
                        }
                        .rule(.class(SiteClasses.row)) {
                            .minSize(.block, .px(44))
                                .alignContent(.center)
                                .gridTemplateColumns(.minmax(.zero, .fr(1)), .length(.auto))
                                .gap(.row, .rem(0.1))
                                .padding(.block, .rem(0.6))
                                .padding(.inline, .zero)
                                .margin(.inline, .zero)
                                .borderRadius(.zero)
                                .adjacentSibling(.class(SiteClasses.row)) {
                                    .border(.blockStart, .px(1), .solid, .var(ThemeVars.rule))
                                }
                                .child(.element("a").after) { .content(.string("")).position(.absolute).inset(.zero) }
                        }
                        .rule(.class(SiteClasses.desc)) {
                            .gridColumn(.range(1, -1))
                                .gridRow(.line(2))
                                .whiteSpace(.normal)
                                .overflow(.visible)
                                .textOverflow(.clip)
                                .fontSize(.rem(0.875))
                        }
                        .rule(.class(SiteClasses.meta)) { .gridColumn(.line(2)).gridRow(.line(1)) }
                        .rule(
                            .class(SiteClasses.railHead) >> .element("a"),
                            .class(SiteClasses.sectionNote) >> .element("a")
                        ) {
                            touchInlineLink
                        }
                        .rule(.class(CVClasses.downloads) >> .element("a")) {
                            .display(.inlineFlex)
                                .alignItems(.center)
                                .minSize(.block, .px(44))
                                .padding(.inline, .rem(1))
                        }
                        .rule(.class(CVClasses.cvContact)) {
                            .display(.grid)
                                .gridTemplateColumns(.repeatAutoFit(.rem(10.5), .fr(1)))
                                .gap(.column, .var(ThemeVars.space3))
                                .descendant(.element("li") + .element("li").before) { .content(.none) }
                                .descendant(.element("li")) {
                                    .border(.blockStart, .px(1), .solid, .var(ThemeVars.rule))
                                }
                                .descendant(.element("a")) {
                                    .display(.flex)
                                        .alignItems(.center)
                                        .minSize(.block, .px(44))
                                        .color(.var(ThemeVars.fg))
                                }
                        }
                        // Single column: the date / release tag (`.when`, order -1) sits above its text.
                        .rule(.class(CVClasses.line), .class(CVClasses.named)) {
                            .gridTemplateColumns(.length(.fr(1))).gap(.row, .rem(0.1))
                        }
                        .rule(.class(CVClasses.when)) { .order(-1).fontSize(.rem(0.8125)) }
                        .rule(.class(SiteClasses.langPills)) {
                            .justifyContent(.start).margin(.blockStart, .rem(0.3))
                        }
                        .rule(.class(CVClasses.cvTitle) >> .element("span")) { .display(.block) }
                        .rule(.class(CVClasses.cvTitle) >> .element("span").before) { .content(.none) }
                        .rule(.class(CVClasses.named)) {
                            .position(.relative)
                                .minSize(.block, .px(44))
                                .alignContent(.center)
                                .padding(.block, .rem(0.6))
                                .adjacentSibling(.class(CVClasses.named)) {
                                    .border(.blockStart, .px(1), .solid, .var(ThemeVars.rule))
                                        .margin(.blockStart, .zero)
                                }
                        }
                }
            }

            .layer(.print) {
                .page {
                    .size(.a4)
                        .margin(.mm(13), .mm(14), .mm(13))
                }
                .media(.print) {
                    .rule(.root) { printRootRule }
                        .rule(.element("html"), .element("body")) {
                            .background(#cssColor("#ffffff"))
                                .color(#cssColor("#111111"))
                                .fontSize(.pt(9.25))
                                .lineHeight(.unitless(1.4))
                        }
                        .rule(.class(ThemeClasses.masthead), .class(CVClasses.downloads)) { .display(.none) }
                        .rule(.class(ThemeClasses.page)) {
                            .width(.auto)
                                .maxWidth(.none)
                                .padding(.zero)
                                .margin(.zero)
                                .containerType(.normal)
                        }
                        .rule(.class(CVClasses.cvHead)) {
                            .margin(.blockEnd, .rem(0.9))
                                .descendant(.element("h1")) { .fontSize(.pt(18)) }
                        }
                        .rule(.class(CVClasses.cvTitle)) { .fontSize(.pt(10)).margin(.blockEnd, .rem(0.4)) }
                        .rule(.class(CVClasses.cvContact)) { .margin(.blockStart, .rem(0.4)).fontSize(.pt(8.25)) }
                        .rule(.element("section") + .element("section")) { .margin(.blockStart, .rem(0.85)) }
                        .rule(.class(ThemeClasses.ledger)) {
                            .display(.block)
                                .clear(.both)
                                .child(.element("h2")) {
                                    .float(.left)
                                        .width(.rem(6.4))
                                        .fontSize(.pt(8.25))
                                        .padding(.block, .rem(0.1))
                                        .breakAfter(.avoid)
                                }
                                .child(.not(.element("h2"))) { .margin(.inlineStart, .rem(7.2)) }
                                .after { .content(.string("")).display(.block).clear(.both) }
                        }
                        .rule(.class(CVClasses.entry)) { printAvoidBreak(sibling: CVClasses.entry, gap: .rem(0.55)) }
                        .rule(.class(CVClasses.points), .class(CVClasses.focus)) {
                            .margin(.blockStart, .rem(0.25))
                                .fontSize(.pt(8.5))
                        }
                        .rule(.class(CVClasses.topics)) { .margin(.blockStart, .rem(0.15)).fontSize(.pt(8.25)) }
                        .rule(.class(CVClasses.named) + .class(CVClasses.named)) { .margin(.blockStart, .rem(0.22)) }
                        .rule(.class(ATSClasses.ats)) {
                            .maxWidth(.none)
                                .fontSize(.pt(9.25))
                                .lineHeight(.unitless(1.38))
                                .descendant(.element("h1")) { .fontSize(.pt(16)) }
                                .descendant(.element("h2")) {
                                    .marginBlock(.rem(0.85), .rem(0.35))
                                        .fontSize(.pt(8))
                                        .breakAfter(.avoid)
                                }
                                .descendant(.element("ul")) { .margin(.blockStart, .rem(0.2)) }
                        }
                        .rule(.class(ATSClasses.atsJob)) {
                            printAvoidBreak(sibling: ATSClasses.atsJob, gap: .rem(0.45))
                        }
                        .rule(.class(SiteClasses.row) > .element("a").after) { .content(.none) }
                }
            }
        }
    }
}
