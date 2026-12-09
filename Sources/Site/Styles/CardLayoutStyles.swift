internal import Esperluette

/// Styles for:
/// - Zero-JS S2 Pill Capsule Sliding Thumb card layout switcher (Rail / Adaptive Wide Grid / Compact List)
/// - Pure HTML/CSS 1:1 minimum-width segmented language capsules (zero inline `style` attrs, strict CSP)
/// - CV Open Source `L2-7c` concentric colored language-dot pills (`H=21px, d=7px, pad-L=7px, gap=5px, pad-R=9.5px`)
enum CardLayoutStyles {
    private static func checkedID(_ id: String) -> CSSSelector {
        .compound([.id(id), .pseudoClass("checked")])
    }

    private static var listFitQuery: CSSMediaQuery { .screen && .minWidth(.rem(38.01)) }
    private static var listHiddenQuery: CSSMediaQuery { .screen && .maxWidth(.rem(38)) }

    static var sheet: AemiCSS.StyleSheet {
        switcherSheet + layoutModesSheet + capsuleAndPillSheet + dynamicColorAndShareSheet
    }

    private static var switcherSheet: AemiCSS.StyleSheet {
        let railChecked = checkedID("now-rail")
        let gridChecked = checkedID("now-grid")
        let listChecked = checkedID("now-list")
        let head = CSSSelector.class(SiteClasses.railHead)
        let sw = CSSSelector.class(SiteClasses.layoutSwitch)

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
                .rule(.class(SiteClasses.railActions)) {
                    .display(.flex).alignItems(.center).gap(.var(ThemeVars.space3))
                }
                .rule(sw) {
                    .position(.relative)
                        .display(.inlineGrid)
                        .gridTemplateColumns(.length(.px(34)), .length(.px(34)), .length(.px(34)))
                        .padding(.px(3))
                        .borderRadius(.px(999))
                        .background(.var(ThemeVars.surface2))
                        .border(.px(1), .solid, .var(ThemeVars.rule))
                        .media(.print) { .display(.none) }
                        .media(listHiddenQuery) {
                            .gridTemplateColumns(.length(.px(34)), .length(.px(34)))
                                .descendant(.attr("for", equals: "now-list")) { .display(.none) }
                        }
                        .before {
                            .content(.string(""))
                                .position(.absolute)
                                .inset(.block, .px(3))
                                .inset(.inlineStart, .px(3))
                                .width(.px(34))
                                .borderRadius(.px(999))
                                .background(.var(ThemeVars.surface))
                                .custom("box-shadow", "0 1px 3px rgb(0 0 0/.09)")
                                .custom("transition", "transform 240ms cubic-bezier(.32,.72,0,1)")
                                .media(.raw("(prefers-reduced-motion:reduce)")) { .custom("transition", "none") }
                        }
                        .descendant(.element("label")) {
                            .position(.relative)
                                .zIndex(1)
                                .height(.px(26))
                                .display(.grid)
                                .alignItems(.center)
                                .justifyContent(.center)
                                .cursor(.pointer)
                                .color(.var(ThemeVars.muted))
                                .transition("color", .ms(180), .ease)
                                .hover { .color(.var(ThemeVars.fg)) }
                                .descendant(.class(SiteClasses.sym)) {
                                    .margin(.inlineStart, .zero).height(.px(13))
                                }
                        }
                }
                .rule((railChecked ~ head) >> sw.before, preserved: true) { .custom("transform", "translateX(0%)") }
                .rule((gridChecked ~ head) >> sw.before, preserved: true) { .custom("transform", "translateX(100%)") }
                .rule((listChecked ~ head) >> sw.before, preserved: true) {
                    .custom("transform", "translateX(200%)")
                        .media(listHiddenQuery) { .custom("transform", "translateX(100%)") }
                }
                .rule(
                    .list([
                        ((railChecked ~ head) >> sw) >> .attr("for", equals: "now-rail"),
                        ((gridChecked ~ head) >> sw) >> .attr("for", equals: "now-grid"),
                        ((listChecked ~ head) >> sw) >> .attr("for", equals: "now-list")
                    ]),
                    preserved: true
                ) { .color(.var(ThemeVars.fg)) }
            }
        }
    }

    private static var layoutModesSheet: AemiCSS.StyleSheet {
        let gridMask = checkedID("now-grid") ~ .class(ThemeClasses.railMask)
        let listMask = checkedID("now-list") ~ .class(ThemeClasses.railMask)
        let rail = CSSSelector.class(ThemeClasses.rail)
        let track = CSSSelector.class(ThemeClasses.railTrack)
        let card = CSSSelector.class(SiteClasses.card)
        let wideHalf: CSSLength = .min(.calc(.vw(50) - .var(ThemeVars.gutter)), .rem(32))
        let wideWidth: CSSLength = .min(.calc(.vw(100) - 2 * .var(ThemeVars.gutter)), .rem(64))

        return AemiCSS.StyleSheet {
            .layer(.overrides) {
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
                                    .width(.percent(100))
                                    .display(.grid)
                                    .gridTemplateColumns(
                                        .length(.rem(7.5)),
                                        .minmax(.zero, .fr(1)),
                                        .length(.auto),
                                        .length(.px(42))
                                    )
                                    .alignItems(.baseline)
                                    .gap(.column, .var(ThemeVars.space3))
                                    .padding(.rem(0.42), .rem(0.55))
                                    .margin(.inline, .rem(-0.55))
                                    .borderColor(.transparent)
                                    .background(.transparent)
                                    .media(.raw("(hover:hover) and (pointer:fine)")) {
                                        .hover { .borderColor(.transparent) }
                                    }
                            }
                            .rule(
                                .list([
                                    (listMask >> card) >> .class(SiteClasses.cardTop),
                                    (listMask >> card) >> .class(SiteClasses.spark),
                                    (listMask >> card) >> .class(SiteClasses.factsUnit)
                                ]),
                                preserved: true
                            ) { .display(.none) }
                            .rule((listMask >> card) >> .class(SiteClasses.repo), preserved: true) {
                                .fontSize(.rem(0.95)).overflow(.hidden).textOverflow(.ellipsis).whiteSpace(.nowrap)
                            }
                            .rule((listMask >> card) >> .class(SiteClasses.about), preserved: true) {
                                .minWidth(.zero).whiteSpace(.nowrap).overflow(.hidden).textOverflow(.ellipsis)
                            }
                            .rule((listMask >> card) >> .class(SiteClasses.facts), preserved: true) {
                                .margin(.zero).padding(.zero).textAlign(.end).whiteSpace(.nowrap)
                            }
                            .rule((listMask >> card) >> .class(SiteClasses.capsule), preserved: true) {
                                .set(SiteVars.capsule, .px(5))
                                    .width(.px(42))
                                    .margin(.zero)
                                    .custom("align-self", "center")
                            }
                    }
            }
        }
    }

    private static var capsuleAndPillSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(SiteClasses.capsuleSeg)) {
                    .flexBasis(.zero)
                        .minWidth(.var(SiteVars.capsule))
                        .height(.percent(100))
                        .borderRadius(.px(1))
                        .firstChild {
                            .custom("border-top-left-radius", "999px")
                                .custom("border-bottom-left-radius", "999px")
                        }
                        .lastChild {
                            .custom("border-top-right-radius", "999px")
                                .custom("border-bottom-right-radius", "999px")
                        }
                }
                .rule(.class(SiteClasses.langPills)) {
                    .display(.inlineFlex)
                        .gap(.rem(0.35))
                        .flexWrap(.wrap)
                        .justifyContent(.end)
                        .alignItems(.center)
                }
                // L2-7c concentric pill: H=21px, border=1px, dot=7px, pad-L=7px, gap=5px, pad-R=9.5px
                .rule(.class(SiteClasses.langPill)) {
                    .display(.inlineFlex)
                        .alignItems(.center)
                        .height(.px(21))
                        .fontSize(.px(11.5))
                        .fontWeight(.medium)
                        .lineHeight(.unitless(1))
                        .borderRadius(.px(999))
                        .color(.var(ThemeVars.muted))
                        .background(.var(ThemeVars.bg))
                        .border(.px(1), .solid, .var(ThemeVars.rule))
                        .whiteSpace(.nowrap)
                        .padding(.inlineStart, .px(7))
                        .padding(.inlineEnd, .px(9.5))
                        .gap(.px(5))
                }
                .rule(.class(SiteClasses.langDot)) {
                    .display(.block).width(.px(7)).height(.px(7)).borderRadius(.px(999)).flexNone()
                }
            }
        }
    }

    private static var dynamicColorAndShareSheet: AemiCSS.StyleSheet {
        var sheet = AemiCSS.StyleSheet {}
        for (lang, hex) in SiteContent.shared.languageColors.sorted(by: { $0.key < $1.key }) {
            sheet =
                sheet
                + AemiCSS.StyleSheet {
                    .layer(.overrides) {
                        .rule(.class(SiteClasses.languageColorClass(lang))) { .custom("background", hex) }
                    }
                }
        }
        for pct in 1 ... 100 {
            sheet =
                sheet
                + AemiCSS.StyleSheet {
                    .layer(.overrides) {
                        .rule(.class(SiteClasses.shareWeightClass(pct))) { .custom("flex-grow", "\(pct)") }
                    }
                }
        }
        return sheet
    }
}
