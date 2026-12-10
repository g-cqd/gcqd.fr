internal import Esperluette

@CSSTokens("cv-head", "cv-title", "cv-contact", "downloads", "entry", "line", "org", "when")
enum CVClasses {
    static let metaLine = CSSClass("meta-line")
    static let points = CSSClass("points")
    static let focus = CSSClass("focus")
    static let topics = CSSClass("topics")
    static let named = CSSClass("named")
    static let namedLink = CSSClass("named-link")
    static let k = CSSClass("k")
    static let v = CSSClass("v")
}

@CSSTokens("ats", "ats-sub", "ats-contact", "ats-job", "ats-job-head", "ats-job-meta", "ats-kv")
enum ATSClasses {}

enum CVStyles {
    private static var bodyInk: CSSColor { .colorMix(in: .oklab, .var(ThemeVars.fg), 76, .var(ThemeVars.bg)) }
    private static var mutedSmall: CSSRuleItem { SiteTheme.mutedSmall }

    private static func atsHeadingBase(size: CSSLength, tracking: CSSLength) -> CSSRuleItem {
        CSSRuleItem.fontFamily(.named("inherit"))
            .fontSize(size)
            .fontWeight(.bold)
            .letterSpacing(tracking)
    }

    static var sheet: AemiCSS.StyleSheet { designedHeader + designedEntries + atsSheet }

    private static var designedHeader: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(CVClasses.cvTitle)) {
                    .color(.var(ThemeVars.muted))
                        .fontSize(.rem(1.125))
                        .marginBlock(.rem(0.25), .var(ThemeVars.space4))
                }
                // "Role · Place" on one line; the touch layer stacks them and drops the separator.
                .rule(.class(CVClasses.cvTitle) >> .element("span").before) {
                    .content(.string(Typography.separator))
                }
                .rule(.class(CVClasses.cvHead)) {
                    .margin(.blockEnd, .var(ThemeVars.space6))
                        .descendant(.element("h1")) { SiteTheme.displayTitleBlock(lineHeight: 1.05) }
                }
                .rule(.class(CVClasses.cvContact)) {
                    mutedSmall
                    CSSRuleItem.margin(.blockStart, .var(ThemeVars.space3))
                        .custom("list-style-type", "\"\"")
                        .padding(.zero)
                        .display(.flex)
                        .flexWrap(.wrap)
                        .descendant(.element("li") + .element("li").before) {
                            .content(.string("·"))
                                .padding(.inline, .em(0.4))
                                .color(.var(ThemeVars.faint))
                        }
                        .descendant(.element("a")) { SiteTheme.mutedHoverLink }
                }
                .rule(.class(CVClasses.downloads)) {
                    .display(.flex)
                        .flexWrap(.wrap)
                        .gap(.var(ThemeVars.space2))
                        .margin(.blockStart, .var(ThemeVars.space4))
                        .fontSize(.rem(0.8125))
                        .descendant(.element("a")) {
                            .textDecoration(.none)
                                .border(.px(1), .solid, .var(ThemeVars.rule))
                                .borderRadius(.px(999))
                                .padding(.rem(0.15), .rem(0.65))
                                .background(.var(ThemeVars.surface))
                                .transition("border-color", .ms(140), .ease)
                                .hover { .borderColor(.var(ThemeVars.faint)) }
                        }
                }
            }
        }
    }

    private static var designedEntries: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(CVClasses.entry) + .class(CVClasses.entry)) {
                    .margin(.blockStart, .var(ThemeVars.space5))
                }
                .rule(.class(CVClasses.line), .class(CVClasses.named)) {
                    .position(.relative)
                        .display(.grid)
                        .gridTemplateColumns(.minmax(.zero, .fr(1)), .length(.auto))
                        .gap(.column, .var(ThemeVars.space4))
                        .alignItems(.baseline)
                }
                .rule(.class(CVClasses.org)) { .fontWeight(.semibold).custom("justify-self", "start") }
                .rule(.class(CVClasses.k)) {
                    .fontWeight(.medium).color(.var(ThemeVars.fg)).textDecoration(.none)
                }
                .rule(.class(CVClasses.namedLink)) {
                    ThemeStyleSheet.squircleRowHighlight
                    SiteTheme.stretchedLinkedRow(
                        blockPad: .rem(0.24),
                        inlinePad: .rem(0.55),
                        negInline: .rem(-0.55),
                        negBlock: .rem(-0.24)
                    )
                }
                .rule(.class(CVClasses.v)) { .color(.var(ThemeVars.muted)) }
                .rule(.class(CVClasses.metaLine)) {
                    mutedSmall
                    CSSRuleItem.letterSpacing(.var(ThemeVars.trackSmall))
                }
                .rule(.class(CVClasses.points)) {
                    .margin(.rem(0.5), .zero, .zero)
                        .padding(.inlineStart, .em(1))
                        .color(bodyInk)
                        .fontSize(.rem(0.875))
                }
                .rule(
                    .class(CVClasses.points) >> (.element("li") + .element("li")),
                    .class(ATSClasses.ats) >> (.element("li") + .element("li"))
                ) { .margin(.blockStart, .rem(0.15)) }
                .rule(.class(CVClasses.points) >> .element("li").marker) {
                    .content(.string("–  ")).color(.var(ThemeVars.faint))
                }
                .rule(.class(CVClasses.focus)) {
                    .margin(.blockStart, .rem(0.5)).color(bodyInk).fontSize(.rem(0.875))
                }
                .rule(.class(CVClasses.topics)) {
                    .margin(.blockStart, .rem(0.25)).color(.var(ThemeVars.muted)).fontSize(.rem(0.875))
                }
                .rule(.class(CVClasses.named) + .class(CVClasses.named)) {
                    .margin(.blockStart, .var(ThemeVars.space2))
                }
                .rule(.class(CVClasses.named) + .class(CVClasses.namedLink)) {
                    .media(.raw("(hover:hover) and (pointer:fine)")) {
                        .margin(.blockStart, .calc(.var(ThemeVars.space2) - .rem(0.24)))
                    }
                }
            }
        }
    }

    private static var atsSheet: AemiCSS.StyleSheet {
        AemiCSS.StyleSheet {
            .layer(.overrides) {
                .rule(.class(ATSClasses.ats)) {
                    .fontFamily(.named("Helvetica Neue"), .named("Helvetica"), .named("Arial"), .sansSerif)
                        .fontVariantLigatures(.none)
                        .fontSize(.rem(0.9375))
                        .lineHeight(.unitless(1.45))
                        .maxWidth(.rem(44))
                }
                .rule(.class(ATSClasses.ats) >> .element("h1")) {
                    atsHeadingBase(size: .rem(1.5), tracking: .zero)
                    CSSRuleItem.lineHeight(.unitless(1.15)).margin(.zero)
                }
                .rule(.class(ATSClasses.ats) >> .element("h2")) {
                    atsHeadingBase(size: .rem(0.75), tracking: .em(0.06))
                    CSSRuleItem.textTransform(.uppercase)
                        .border(.blockEnd, .px(1), .solid, .var(ThemeVars.rule))
                        .padding(.blockEnd, .rem(0.2))
                        .marginBlock(.rem(1.25), .rem(0.55))
                        .color(.var(ThemeVars.fg))
                }
                .rule(.class(ATSClasses.ats) >> .element("ul")) {
                    .margin(.rem(0.35), .zero, .zero)
                        .padding(.inlineStart, .rem(1.25))
                }
                .rule(.class(ATSClasses.atsSub)) { .color(.var(ThemeVars.muted)).margin(.blockStart, .rem(0.15)) }
                .rule(.class(ATSClasses.atsContact)) {
                    mutedSmall
                    CSSRuleItem.margin(.blockStart, .rem(0.4))
                        .descendant(.element("a")) { SiteTheme.mutedHoverLink }
                }
                .rule(.class(ATSClasses.atsJob) + .class(ATSClasses.atsJob)) { .margin(.blockStart, .rem(0.75)) }
                .rule(.class(ATSClasses.atsJobHead)) {
                    SiteTheme.spaceBetweenRow(gap: .rem(1))
                    CSSRuleItem.descendant(.element("span")) {
                        mutedSmall
                        CSSRuleItem.whiteSpace(.nowrap)
                    }
                }
                .rule(.class(ATSClasses.atsJobMeta)) {
                    mutedSmall
                    CSSRuleItem.margin(.blockStart, .rem(0.1))
                }
                .rule(.class(ATSClasses.atsKv) + .class(ATSClasses.atsKv)) { .margin(.blockStart, .rem(0.25)) }
            }
        }
    }
}
