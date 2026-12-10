internal import Esperluette

@CSSTokens(
    "card-more-item",
    "card-ghost",
    "ghost-card-body",
    "ghost-list-label",
    "row-fit",
    "row-tagged",
    "capsule-veil"
)
enum CardLayoutClasses {}

/// Styles for:
/// - Zero-JS V1 borderless macOS toolbar card layout switcher (Rail / Adaptive Wide Grid / Compact List)
/// - C6 trailing dashed GitHub ghost card (Rail & Grid) and L5 quiet right-aligned trailing link (List)
/// - Language capsules and concentric pills via `LanguagePillStyles`
enum CardLayoutStyles {
    private static func checkedID(_ id: String) -> CSSSelector {
        .compound([.id(id), .pseudoClass("checked")])
    }

    private static func listCell(_ col: Int) -> CSSRuleItem {
        CSSRuleItem.gridColumn(.line(col)).gridRow(.line(1))
    }

    private static var listFitQuery: CSSMediaQuery { .screen && .minWidth(38.01.rem) }
    private static var listHiddenQuery: CSSMediaQuery { .screen && .maxWidth(38.rem) }

    static var hiddenRadioRule: CSSRuleItem {
        CSSRuleItem.position(.absolute)
            .width(1.px)
            .height(1.px)
            .overflow(.hidden)
            .clipPath(.inset(50.pct))
            .whiteSpace(.nowrap)
    }

    static var repoLedgerGridRule: CSSRuleItem {
        CSSRuleItem.display(.grid)
            .gridTemplateColumns(
                .length(7.5.rem + ThemeVars.space5 - ThemeVars.space3),
                .minmax(.zero, 1.fr),
                .length(.auto),
                .length(42.px)
            )
            .alignItems(.baseline)
            .gap(.column, .var(ThemeVars.space3))
            .padding(0.42.rem, 0.55.rem)
            .margin(.inline, -0.55.rem)
    }

    static var sheet: AemiCSS.StyleSheet {
        switcherSheet + layoutModesSheet + LanguagePillStyles.sheet
    }

    private static var activeSwitchStyle: CSSRuleItem {
        CSSRuleItem.color(.var(ThemeVars.fg))
            .background(.colorMix(in: .oklab, .var(ThemeVars.fg), 8.5, .transparent))
            .media(.raw("(prefers-reduced-transparency:reduce)")) {
                background(ThemeVars.surface2)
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

        return StyleSheet {
            Layer(.overrides) {
                Rule(.class(SiteClasses.railWrap) > .element("input")) { hiddenRadioRule }
                // V1: Borderless macOS toolbar icons with subtle squircle active/hover fill
                Rule(sw) {
                    display(.inlineFlex)
                    alignItems(.center)
                    gap(2.px)
                    margin(.inlineEnd, -6.px)
                    Media(.print) { display(.none) }
                    Media(listHiddenQuery) {
                        Descendant(.attr("for", equals: "now-list")) { display(.none) }
                    }
                    Descendant(.element("label")) {
                        width(28.px)
                        height(26.px)
                        display(.grid)
                        alignItems(.center)
                        justifyContent(.center)
                        borderRadius(7.px)
                        cursor(.pointer)
                        color(ThemeVars.faint)
                        transition(
                            .item(property: "color", duration: 140.ms),
                            .item(property: "background-color", duration: 140.ms)
                        )
                        Supports(.supportsCornerShape(.squircle)) {
                            cornerShape(.squircle)
                            borderRadius(9.px)
                        }
                        Media(.raw("(prefers-reduced-motion:reduce)")) { transitionNone() }
                        Media(.raw("(hover:hover) and (pointer:fine)")) {
                            Hover {
                                color(ThemeVars.fg)
                                background(hoverBg)
                            }
                            Media(.raw("(prefers-reduced-transparency:reduce)")) {
                                Hover { background(ThemeVars.surface2) }
                            }
                        }
                        Descendant(SiteClasses.sym) {
                            margin(.inlineStart, .zero)
                            height(13.px)
                        }
                    }
                }
                Rule(activeLabels, preserved: true) { activeSwitchStyle }
                Media(listHiddenQuery) {
                    Rule(.id("now-list"), preserved: true) { display(.none) }
                    Rule(fallbackGridLabel, preserved: true) { activeSwitchStyle }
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
        let wideHalf: CSSLength = .min(50.vw - ThemeVars.gutter, 32.rem)
        let wideWidth: CSSLength = .min(100.vw - 2 * ThemeVars.gutter, 64.rem)

        return StyleSheet {
            Layer(.overrides) {
                Rule(ghostCard) {
                    background(.transparent)
                    borderStyle(.dashed)
                    justifyContent(.end)
                    padding(SiteVars.pad)
                    transition(
                        .item(property: "border-color", duration: 140.ms),
                        .item(property: "background-color", duration: 140.ms)
                    )
                    Hover {
                        background(ThemeVars.surface)
                        borderStyle(.solid)
                        borderColor(ThemeVars.faint)
                    }
                    Descendant(SiteClasses.repo) {
                        display(.inlineFlex)
                        alignItems(.baseline)
                        fontSize(1.15.rem)
                    }
                }
                Rule(CardLayoutClasses.ghostCardBody) {
                    display(.flex)
                    flexDirection(.column)
                    gap(ThemeVars.space2)
                    margin(.blockStart, .auto)
                }
                Rule(CardLayoutClasses.ghostListLabel) {
                    display(.none)
                    alignItems(.center)
                    fontVariantNumeric(.tabularNums)
                }
                Rule(.list([gridMask, listMask]), preserved: true) {
                    margin(.inline, .zero)
                    overflow(.visible)
                }
                Rule(gridMask, preserved: true) {
                    width(wideWidth)
                    margin(.inline, 50.pct - wideHalf)
                }
                Rule(.list([gridMask >> rail, listMask >> rail]), preserved: true) {
                    overflow(.visible)
                    CSSRuleItem.paddingBlock(.zero)
                    custom("mask-image", "none")
                    custom("-webkit-mask-image", "none")
                }
                Rule(
                    .list([
                        gridMask > .attr("aria-hidden", equals: "true"),
                        listMask > .attr("aria-hidden", equals: "true"),
                        gridMask >> track.before,
                        gridMask >> track.after,
                        listMask >> track.before,
                        listMask >> track.after
                    ]),
                    preserved: true
                ) { display(.none) }
                Rule(.list([gridMask >> track, listMask >> track]), preserved: true) {
                    display(.grid)
                    custom("grid-template-columns", "repeat(auto-fill,minmax(min(18.5rem,100%),1fr))")
                    gap(ThemeVars.space4)
                }
                Rule(
                    .list([(gridMask >> track) > .element("li"), (listMask >> track) > .element("li")]),
                    preserved: true
                ) {
                    flexBasis(.auto)
                    display(.flex)
                    minWidth(.zero)
                }
                Media(listFitQuery) {
                    Rule(listMask, preserved: true) { width(100.pct) }
                    Rule(listMask >> track, preserved: true) {
                        custom("grid-template-columns", "minmax(0,1fr)")
                        gap(0.15.rem)
                    }
                    Rule(listMask >> card, preserved: true) {
                        ThemeStyleSheet.squircleRowHighlight
                        repoLedgerGridRule
                        minHeight(.auto)
                        borderNone()
                        background(.transparent)
                    }
                    Rule((listMask >> card) >> .class(SiteClasses.cardTop), preserved: true) {
                        custom("display", "contents")
                    }
                    Rule(
                        .list([
                            (listMask >> card) >> .class(SiteClasses.owner),
                            (listMask >> card) >> .class(SiteClasses.spark),
                            (listMask >> card) >> .class(SiteClasses.facts)
                        ]),
                        preserved: true
                    ) { display(.none) }
                    Rule(
                        .list([
                            (listMask >> card) >> .class(SiteClasses.repo),
                            (listMask >> card) >> .class(SiteClasses.about)
                        ]),
                        preserved: true
                    ) {
                        overflow(.hidden)
                        textOverflow(.ellipsis)
                        whiteSpace(.nowrap)
                    }
                    Rule((listMask >> card) >> .class(SiteClasses.repo), preserved: true) {
                        listCell(1)
                        fontSize(0.95.rem)
                    }
                    Rule((listMask >> card) >> .class(SiteClasses.about), preserved: true) {
                        listCell(2)
                        minWidth(.zero)
                    }
                    Rule((listMask >> card) >> .class(SiteClasses.stars), preserved: true) {
                        listCell(3)
                        justifySelf(.end)
                        whiteSpace(.nowrap)
                    }
                    Rule((listMask >> card) >> .class(SiteClasses.capsule), preserved: true) {
                        listCell(4)
                        set(SiteVars.capsule, 5.px)
                        width(42.px)
                        margin(.zero)
                        alignSelf(.center)
                    }
                    Rule((listMask >> track) > .class(CardLayoutClasses.cardMoreItem), preserved: true) {
                        display(.flex)
                        justifyContent(.end)
                        margin(.blockStart, ThemeVars.space3)
                    }
                    Rule(listMask >> ghostCard, preserved: true) {
                        flexNone()
                        width(.auto)
                        display(.inlineFlex)
                        alignItems(.center)
                        padding(.zero)
                        margin(.zero)
                        borderNone()
                        borderRadius(.zero)
                        overflow(.visible)
                        background(.transparent)
                        fontSize(0.8125.rem)
                        color(ThemeVars.muted)
                        Hover {
                            background(.transparent)
                            color(ThemeVars.fg)
                        }
                    }
                    Rule((listMask >> ghostCard) >> .class(CardLayoutClasses.ghostCardBody), preserved: true) {
                        display(.none)
                    }
                    Rule((listMask >> ghostCard) >> .class(CardLayoutClasses.ghostListLabel), preserved: true) {
                        display(.inlineFlex)
                    }
                }
            }
        }
    }
}
