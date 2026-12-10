internal import Esperluette

@CSSTokens("card-more-item", "card-ghost", "ghost-card-body", "ghost-list-label", "row-fit", "row-tagged")
enum CardLayoutClasses {}

/// Styles for:
/// - Zero-JS S2 Pill Capsule Sliding Thumb card layout switcher (Rail / Adaptive Wide Grid / Compact List)
/// - Pure HTML/CSS 1:1 minimum-width segmented language capsules (zero inline `style` attrs, strict CSP)
/// - CV Open Source `L2-7c` concentric colored language-dot pills (`H=21px, d=7px, pad-L=7px, gap=5px, pad-R=9.5px`)
enum CardLayoutStyles {
    private static func checkedID(_ id: String) -> CSSSelector {
        .compound([.id(id), .pseudoClass("checked")])
    }

    private static func listCell(_ col: Int) -> CSSRuleItem {
        CSSRuleItem.gridColumn(.line(col)).gridRow(.line(1))
    }

    private static var listFitQuery: CSSMediaQuery { .screen && .minWidth(.rem(38.01)) }
    private static var listHiddenQuery: CSSMediaQuery { .screen && .maxWidth(.rem(38)) }

    static var sheet: AemiCSS.StyleSheet {
        switcherSheet + layoutModesSheet + LanguagePillStyles.sheet
    }

    private static var activeSwitchStyle: CSSRuleItem {
        CSSRuleItem.color(.var(ThemeVars.fg))
            .background(.colorMix(in: .oklab, .var(ThemeVars.fg), 8.5, .transparent))
            .media(.raw("(prefers-reduced-transparency:reduce)")) {
                .background(.var(ThemeVars.surface2))
            }
    }

    private static var switcherSheet: AemiCSS.StyleSheet {
        let railChecked = checkedID("now-rail")
        let gridChecked = checkedID("now-grid")
        let listChecked = checkedID("now-list")
        let head = CSSSelector.class(SiteClasses.railHead)
        let sw = CSSSelector.class(SiteClasses.layoutSwitch)
        let activeLabels = CSSSelector.list([
            ((railChecked ~ head) >> sw) >> .attr("for", equals: "now-rail"),
            ((gridChecked ~ head) >> sw) >> .attr("for", equals: "now-grid"),
            ((listChecked ~ head) >> sw) >> .attr("for", equals: "now-list")
        ])
        let fallbackGridLabel = ((listChecked ~ head) >> sw) >> .attr("for", equals: "now-grid")
        let hoverBg: CSSColor = .colorMix(in: .oklab, .var(ThemeVars.fg), 6, .transparent)

        return AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(SiteClasses.railWrap) > .element("input")) {
                    .position(.absolute)
                        .width(.px(1))
                        .height(.px(1))
                        .overflow(.hidden)
                        .clipPath(.inset(.percent(50)))
                        .whiteSpace(.nowrap)
                }
                // V1: Borderless macOS toolbar icons with subtle squircle active/hover fill
                .rule(sw) {
                    .display(.inlineFlex)
                        .alignItems(.center)
                        .gap(.px(2))
                        .margin(.inlineEnd, .px(-6))
                        .media(.print) { .display(.none) }
                        .media(listHiddenQuery) {
                            .descendant(.attr("for", equals: "now-list")) { .display(.none) }
                        }
                        .descendant(.element("label")) {
                            .width(.px(28))
                                .height(.px(26))
                                .display(.grid)
                                .alignItems(.center)
                                .justifyContent(.center)
                                .borderRadius(.px(7))
                                .cursor(.pointer)
                                .color(.var(ThemeVars.faint))
                                .custom("transition", "color 140ms ease,background-color 140ms ease")
                                .supports(.supportsCornerShape(.squircle)) {
                                    .cornerShape(.superellipse(1.65)).borderRadius(.px(9))
                                }
                                .media(.raw("(prefers-reduced-motion:reduce)")) { .custom("transition", "none") }
                                .media(.raw("(hover:hover) and (pointer:fine)")) {
                                    .hover { .color(.var(ThemeVars.fg)).background(hoverBg) }
                                        .media(.raw("(prefers-reduced-transparency:reduce)")) {
                                            .hover { .background(.var(ThemeVars.surface2)) }
                                        }
                                }
                                .descendant(.class(SiteClasses.sym)) {
                                    .margin(.inlineStart, .zero).height(.px(13))
                                }
                        }
                }
                .rule(activeLabels, preserved: true) { activeSwitchStyle }
                .media(listHiddenQuery) {
                    .rule(fallbackGridLabel, preserved: true) { activeSwitchStyle }
                }
            }
        }
    }

    private static var layoutModesSheet: AemiCSS.StyleSheet {
        let gridMask = checkedID("now-grid") ~ .class(ThemeClasses.railMask)
        let listMask = checkedID("now-list") ~ .class(ThemeClasses.railMask)
        let rail = CSSSelector.class(ThemeClasses.rail)
        let track = CSSSelector.class(ThemeClasses.railTrack)
        let card = CSSSelector.class(SiteClasses.card)
        let ghostCard = CSSSelector.compound([.class(SiteClasses.card), .class(CardLayoutClasses.cardGhost)])
        let wideHalf: CSSLength = .min(.calc(.vw(50) - .var(ThemeVars.gutter)), .rem(32))
        let wideWidth: CSSLength = .min(.calc(.vw(100) - 2 * .var(ThemeVars.gutter)), .rem(64))

        return AemiCSS.StyleSheet {
            .layer(.overrides) {
                // C6 trailing ghost card (Rail & Grid)
                .rule(ghostCard) {
                    .background(.transparent)
                        .custom("border-style", "dashed")
                        .justifyContent(.end)
                        .padding(.var(SiteVars.pad))
                        .transition(
                            .item(property: "border-color", duration: .ms(140)),
                            .item(property: "background-color", duration: .ms(140))
                        )
                        .hover {
                            .background(.var(ThemeVars.surface))
                                .custom("border-style", "solid")
                                .borderColor(.var(ThemeVars.faint))
                        }
                        .descendant(.class(SiteClasses.repo)) {
                            .display(.inlineFlex).alignItems(.baseline).fontSize(.rem(1.15))
                        }
                }
                .rule(.class(CardLayoutClasses.ghostCardBody)) {
                    .display(.flex).flexDirection(.column).gap(.var(ThemeVars.space2)).margin(.blockStart, .auto)
                }
                .rule(.class(CardLayoutClasses.ghostListLabel)) {
                    .display(.none).alignItems(.center).fontVariantNumeric(.tabularNums)
                }
                .rule(.list([gridMask, listMask]), preserved: true) { .margin(.inline, .zero).overflow(.visible) }
                .rule(gridMask, preserved: true) {
                    .width(wideWidth).margin(.inline, .calc(.percent(50) - wideHalf))
                }
                .rule(.list([gridMask >> rail, listMask >> rail]), preserved: true) {
                    .overflow(.visible)
                        .paddingBlock(.zero)
                        .custom("mask-image", "none")
                        .custom("-webkit-mask-image", "none")
                }
                .rule(
                    .list([
                        gridMask > .attr("aria-hidden", equals: "true"),
                        listMask > .attr("aria-hidden", equals: "true"),
                        gridMask >> track.before,
                        gridMask >> track.after,
                        listMask >> track.before,
                        listMask >> track.after
                    ]),
                    preserved: true
                ) { .display(.none) }
                .rule(.list([gridMask >> track, listMask >> track]), preserved: true) {
                    .display(.grid)
                        .custom("grid-template-columns", "repeat(auto-fill,minmax(min(18.5rem,100%),1fr))")
                        .gap(.var(ThemeVars.space4))
                }
                .rule(
                    .list([(gridMask >> track) > .element("li"), (listMask >> track) > .element("li")]),
                    preserved: true
                ) { .flexBasis(.auto).display(.flex).minWidth(.zero) }
                // Compact 4-column list ONLY when the measure fits (>= 38.01rem); narrower falls back to cards.
                .media(listFitQuery) {
                    .rule(listMask, preserved: true) { .width(.percent(100)) }
                        .rule(listMask >> track, preserved: true) {
                            .custom("grid-template-columns", "minmax(0,1fr)").gap(.rem(0.15))
                        }
                        .rule(listMask >> card, preserved: true) {
                            ThemeStyleSheet.squircleRowHighlight
                            CSSRuleItem.minHeight(.auto)
                                .display(.grid)
                                .gridTemplateColumns(
                                    .length(.calc(.rem(7.5) + .var(ThemeVars.space5) - .var(ThemeVars.space3))),
                                    .minmax(.zero, .fr(1)),
                                    .length(.auto),
                                    .length(.px(42))
                                )
                                .alignItems(.baseline)
                                .gap(.column, .var(ThemeVars.space3))
                                .padding(.rem(0.42), .rem(0.55))
                                .margin(.inline, .rem(-0.55))
                                .borderNone()
                                .background(.transparent)
                        }
                        .rule((listMask >> card) >> .class(SiteClasses.cardTop), preserved: true) {
                            .custom("display", "contents")
                        }
                        .rule(
                            .list([
                                (listMask >> card) >> .class(SiteClasses.owner),
                                (listMask >> card) >> .class(SiteClasses.spark),
                                (listMask >> card) >> .class(SiteClasses.facts)
                            ]),
                            preserved: true
                        ) { .display(.none) }
                        .rule(
                            .list([
                                (listMask >> card) >> .class(SiteClasses.repo),
                                (listMask >> card) >> .class(SiteClasses.about)
                            ]),
                            preserved: true
                        ) { .overflow(.hidden).textOverflow(.ellipsis).whiteSpace(.nowrap) }
                        .rule((listMask >> card) >> .class(SiteClasses.repo), preserved: true) {
                            listCell(1)
                            CSSRuleItem.fontSize(.rem(0.95))
                        }
                        .rule((listMask >> card) >> .class(SiteClasses.about), preserved: true) {
                            listCell(2)
                            CSSRuleItem.minWidth(.zero)
                        }
                        .rule((listMask >> card) >> .class(SiteClasses.stars), preserved: true) {
                            listCell(3)
                            CSSRuleItem.custom("justify-self", "end").whiteSpace(.nowrap)
                        }
                        .rule((listMask >> card) >> .class(SiteClasses.capsule), preserved: true) {
                            listCell(4)
                            CSSRuleItem.set(SiteVars.capsule, .px(5))
                                .width(.px(42))
                                .margin(.zero)
                                .custom("align-self", "center")
                        }
                        // L5 quiet right-aligned trailing link in List mode (no arrow hover animation)
                        .rule((listMask >> track) > .class(CardLayoutClasses.cardMoreItem), preserved: true) {
                            .display(.flex).justifyContent(.end).margin(.blockStart, .var(ThemeVars.space3))
                        }
                        .rule(listMask >> ghostCard, preserved: true) {
                            .flexNone()
                                .width(.auto)
                                .display(.inlineFlex)
                                .alignItems(.center)
                                .padding(.zero)
                                .margin(.zero)
                                .borderNone()
                                .borderRadius(.zero)
                                .overflow(.visible)
                                .background(.transparent)
                                .fontSize(.rem(0.8125))
                                .color(.var(ThemeVars.muted))
                                .hover { .background(.transparent).color(.var(ThemeVars.fg)) }
                        }
                        .rule((listMask >> ghostCard) >> .class(CardLayoutClasses.ghostCardBody), preserved: true) {
                            .display(.none)
                        }
                        .rule((listMask >> ghostCard) >> .class(CardLayoutClasses.ghostListLabel), preserved: true) {
                            .display(.inlineFlex)
                        }
                }
            }
        }
    }
}
