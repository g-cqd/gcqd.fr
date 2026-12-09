internal import Esperluette

enum SiteTheme {
    /// Secondary text: small and muted. Shared by repo-card blurbs, CV meta lines and article meta.
    static var mutedSmall: CSSRuleItem {
        CSSRuleItem.fontSize(.rem(0.8125)).color(.var(ThemeVars.muted))
    }

    static var mutedHoverLink: CSSRuleItem {
        CSSRuleItem.textDecoration(.none)
            .transition("color", .ms(140), .ease)
            .hover { .color(.var(ThemeVars.fg)) }
    }

    static var displayTitleSize: CSSLength {
        CSSLength.clamp(
            min: .rem(1.75),
            preferred: .calc(.rem(1.2) + .vw(2.4)),
            max: .rem(2.75)
        )
    }

    static func displayTitleBlock(
        lineHeight: Double,
        weight: CSSTypographyValue.FontWeight? = nil,
        blockMargin: CSSLength? = nil
    ) -> CSSRuleItem {
        var item = CSSRuleItem.fontFamily(.var(ThemeVars.fontDisplay))
            .fontSize(displayTitleSize)
            .letterSpacing(.em(-0.025))
            .lineHeight(.unitless(lineHeight))
        if let weight { item = item.fontWeight(weight) }
        if let blockMargin { item = item.margin(.block, blockMargin) }
        return item
    }

    static func squircleRadius(_ radius: CSSLength) -> CSSRuleItem {
        CSSRuleItem.supports(.supportsCornerShape(.squircle)) {
            .cornerShape(.superellipse(1.65))
                .borderRadius(radius)
        }
    }

    static func flexWrapCenter(gapBlock: CSSLength, gapInline: CSSLength) -> CSSRuleItem {
        CSSRuleItem.display(.flex)
            .flexWrap(.wrap)
            .alignItems(.center)
            .gap(gapBlock, gapInline)
    }

    static func spaceBetweenRow(gap: CSSLength) -> CSSRuleItem {
        CSSRuleItem.display(.flex)
            .justifyContent(.spaceBetween)
            .alignItems(.baseline)
            .gap(gap)
    }

    static var styleSheet: AemiCSS.StyleSheet {
        ThemeStyleSheet.base + homeAndLedger + CardLayoutStyles.sheet + CVStyles.sheet + ArticleStyles.sheet
            + hoverTaxonomySheet + TouchPrintStyles.sheet
    }

    private static var hoverTaxonomySheet: AemiCSS.StyleSheet {
        let nonObfContactLink =
            CSSSelector.class(CVClasses.cvContact)
            >> .compound([.element("a"), .not(.class(.preserved("obf-text")))])
        return ThemeStyleSheet.squirclePillRules(
            for: [
                .class(SiteClasses.sectionNote) >> .element("a"),
                .class(SiteClasses.railHead) >> .element("a"),
                .class(CVClasses.org),
                .class(CVClasses.k),
                nonObfContactLink
            ],
            in: .overrides
        )
            + ThemeStyleSheet.prosePillRules(
                for: [
                    .class(SiteClasses.lede) >> .element("a"),
                    .class(SiteClasses.prose) >> .element("a"),
                    .class(CVClasses.points) >> .element("a")
                ],
                in: .overrides
            )
    }

    private static var homeAndLedger: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .fontFace(family: "Inter Display Web", url: "/assets/fonts/InterDisplay-Medium.woff2", weight: .medium)
                .fontFace(
                    family: "Inter Display Web",
                    url: "/assets/fonts/InterDisplay-SemiBold.woff2",
                    weight: .semibold
                )

                .layer(.overrides) {
                    .rule(.class(SiteClasses.lede)) {
                        .color(.var(ThemeVars.muted))
                            .maxWidth(.em(34))
                            .margin(.blockEnd, .var(ThemeVars.space6))
                            .descendant(.element("a")) { .color(.var(ThemeVars.fg)) }
                    }
                    .rule(.class(SiteClasses.railWrap)) { .margin(.blockEnd, .var(ThemeVars.space6)) }
                    .rule(.class(SiteClasses.railHead)) {
                        flexWrapCenter(gapBlock: .var(ThemeVars.space2), gapInline: .var(ThemeVars.space4))
                        CSSRuleItem.justifyContent(.spaceBetween)
                            .margin(.blockEnd, .var(ThemeVars.space2))
                            .child(.element("h2")) {
                                .fontSize(.rem(0.9375))
                                    .fontWeight(.regular)
                                    .color(.var(ThemeVars.muted))
                                    .whiteSpace(.nowrap)
                            }
                            .descendant(.element("a")) {
                                CSSRuleItem.display(.inlineFlex)
                                    .alignItems(.center)
                                    .whiteSpace(.nowrap)
                                    .fontSize(.rem(0.8125))
                                    .color(.var(ThemeVars.muted))
                                mutedHoverLink
                            }
                    }
                    .rule(.class(ThemeClasses.railTrack)) {
                        .display(.flex)
                            .gap(.var(ThemeVars.space4))
                            .padding(.zero)
                            .margin(.zero)
                            .listStyleNone()
                            .child(.element("li")) {
                                .flex(
                                    0,
                                    0,
                                    .min(.calc((.var(ThemeVars.measure) - .var(ThemeVars.space4)) / 2), .vw(78))
                                )
                                .scrollSnapAlign(.start)
                                .display(.flex)
                            }
                    }
                    .rule(.class(SiteClasses.card)) {
                        .set(SiteVars.pad, #cssLength("1rem"))
                            .set(SiteVars.capsule, #cssLength("4px"))
                            .set(SiteVars.hug, #cssLength("8px"))
                            .set(SiteVars.cardR, .calc(.var(SiteVars.hug) + .var(SiteVars.capsule) / 2 + .px(1)))
                            .position(.relative)
                            .flex(1)
                            .display(.flex)
                            .flexDirection(.column)
                            .gap(.var(ThemeVars.space2))
                            .minHeight(.rem(12.5))
                            .padding(.var(SiteVars.pad), .var(SiteVars.pad), .var(SiteVars.hug))
                            .background(.var(ThemeVars.surface))
                            .border(.px(1), .solid, .var(ThemeVars.rule))
                            .borderRadius(.var(SiteVars.cardR))
                            .overflow(.clip)
                            .textDecoration(.none)
                            .color(.inherit)
                            .transition("border-color", .ms(140), .ease)
                            .hover { .borderColor(.var(ThemeVars.faint)) }
                            .child(.not(.class(SiteClasses.spark))) { .position(.relative).zIndex(1) }
                        squircleRadius(.calc(.var(SiteVars.cardR) * 1.28))
                    }
                    .rule(.class(SiteClasses.cardTop)) {
                        spaceBetweenRow(gap: .var(ThemeVars.space2))
                    }
                    .rule(.class(SiteClasses.owner)) {
                        .fontSize(.rem(0.8125))
                            .letterSpacing(.var(ThemeVars.trackSmall))
                            .color(.var(ThemeVars.muted))
                            .lineHeight(.unitless(1.2))
                    }
                    .rule(.class(SiteClasses.stars)) {
                        .display(.inlineFlex)
                            .alignItems(.baseline)
                            .gap(.em(0.24))
                            .fontSize(.rem(0.8125))
                            .letterSpacing(.var(ThemeVars.trackSmall))
                            .fontVariantNumeric(.tabularNums)
                            .color(.var(ThemeVars.muted))
                            .lineHeight(.unitless(1.2))
                            .descendant(.class(SiteClasses.sym)) {
                                .height(.em(0.78))
                                    .margin(.inlineStart, .zero)
                                    .verticalAlign(.em(-0.04))
                            }
                    }
                    .rule(.class(SiteClasses.repo)) {
                        .fontFamily(.var(ThemeVars.fontDisplay))
                            .fontWeight(.medium)
                            .letterSpacing(.em(-0.025))
                            .fontSize(.rem(1.6))
                            .lineHeight(.unitless(1.05))
                            .overflowWrap(.anywhere)
                    }
                    .rule(.class(SiteClasses.about)) {
                        mutedSmall
                        CSSRuleItem.lineHeight(.unitless(1.45))
                    }
                    .rule(.class(SiteClasses.facts)) {
                        .display(.block)
                            .margin(.blockStart, .auto)
                            .padding(.blockStart, .var(ThemeVars.space3))
                            .position(.relative)
                            .zIndex(1)
                            .fontSize(.rem(0.75))
                            .letterSpacing(.var(ThemeVars.trackSmall))
                            .color(.var(ThemeVars.muted))
                            .fontVariantNumeric(.tabularNums)
                            .descendant(.element("b")) { .color(.var(ThemeVars.fg)).fontWeight(.medium) }
                    }
                    .rule(.class(SiteClasses.mono)) {
                        .fontFamily(.var(ThemeVars.fontMono))
                            .fontSize(.em(0.92))
                            .letterSpacing(.zero)
                            .fontVariantNumeric(.tabularNums)
                    }
                    .rule(.class(SiteClasses.spark), preserved: true) {
                        .position(.absolute)
                            .zIndex(0)
                            .inset(.inline, .zero)
                            .width(.percent(100))
                            .maxWidth(.none)
                            .inset(.blockEnd, .calc(.var(SiteVars.hug) + .var(SiteVars.capsule)))
                            .height(.rem(2.75))
                            .color(.var(ThemeVars.rule))
                            .pointerEvents(.none)
                            .maskImage(
                                .linearGradient(
                                    .toBottom,
                                    [.stop(.validatedHex("#000000"), .percent(35)), .color(.transparent)]
                                )
                            )
                    }
                    .rule(.class(SiteClasses.capsule), preserved: true) {
                        .display(.flex)
                            .gap(.px(1.5))
                            .width(.calc(.percent(100) + 2 * (.var(SiteVars.pad) - .var(SiteVars.hug))))
                            .maxWidth(.none)
                            .height(.var(SiteVars.capsule))
                            .margin(.blockStart, .zero)
                            .margin(.inline, .calc(.var(SiteVars.hug) - .var(SiteVars.pad)))
                            .flexNone()
                    }
                    // On fine-pointer desktop, bleed row highlight softly; keep flush on narrow/touch viewports.
                    .rule(.class(SiteClasses.row)) {
                        ThemeStyleSheet.squircleRowHighlight
                        CSSRuleItem.position(.relative)
                            .zIndex(0)
                            .display(.grid)
                            .gridTemplateColumns(.length(.auto), .minmax(.zero, .fr(1)), .length(.auto))
                            .alignItems(.baseline)
                            .gap(.column, .var(ThemeVars.space2))
                            .padding(.block, .rem(0.36))
                            .media(.raw("(hover:hover) and (pointer:fine)")) {
                                .padding(.inline, .rem(0.55)).margin(.inline, .rem(-0.55))
                            }
                            .child(.element("a")) {
                                CSSRuleItem.fontWeight(.medium)
                                    .textDecoration(.none)
                                    .after { .content(.string("")).position(.absolute).inset(.zero) }
                            }
                    }
                    .rule(.class(SiteClasses.desc)) {
                        .color(.var(ThemeVars.muted))
                            .overflow(.hidden)
                            .textOverflow(.ellipsis)
                            .whiteSpace(.nowrap)
                            .minWidth(.zero)
                    }
                    .rule(.class(SiteClasses.meta), .class(CVClasses.when)) {
                        .color(.var(ThemeVars.muted))
                            .fontVariantNumeric(.tabularNums)
                            .fontSize(.rem(0.8125))
                            .letterSpacing(.var(ThemeVars.trackSmall))
                            .whiteSpace(.nowrap)
                    }
                    .rule(.class(SiteClasses.tag)) {
                        .fontSize(.rem(0.75))
                            .color(.var(ThemeVars.muted))
                            .border(.px(1), .solid, .var(ThemeVars.rule))
                            .padding(.zero, .em(0.4))
                            .borderRadius(.px(4))
                    }
                    .rule(.class(SiteClasses.sectionNote)) {
                        .fontSize(.rem(0.8125))
                            .color(.var(ThemeVars.muted))
                            .margin(.blockStart, .var(ThemeVars.space3))
                            .descendant(.element("a")) {
                                CSSRuleItem.display(.inlineFlex).alignItems(.center)
                                mutedHoverLink
                            }
                    }
                    .rule(.class(SiteClasses.sym), preserved: true) {
                        .display(.inlineBlock)
                            .height(.em(0.76))
                            .width(.auto)
                            .verticalAlign(.em(-0.06))
                            .margin(.inlineStart, .em(0.22))
                            .flexNone()
                    }
                    .rule(.class(SiteClasses.visuallyHidden)) {
                        .position(.absolute)
                            .width(.px(1))
                            .height(.px(1))
                            .padding(.zero)
                            .margin(.px(-1))
                            .overflow(.hidden)
                            .clipPath(.inset(.percent(50)))
                            .whiteSpace(.nowrap)
                            .borderNone()
                    }
                }
        }
    }
}
