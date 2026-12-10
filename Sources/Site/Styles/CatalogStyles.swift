internal import Esperluette

@CSSTokens(
    "catalog-services",
    "catalog-service",
    "catalog-service-top",
    "catalog-service-title",
    "catalog-service-desc",
    "catalog-wrap",
    "catalog-filters",
    "catalog-list",
    "catalog-row"
)
enum CatalogClasses {}

/// P1 zero-JS catalog page styles (`/projects` & `/fr/projects`) using AemiCSS v3 statement DSL.
enum CatalogStyles {
    static let filterSlugs = ["all", "swift", "shell", "typescript", "python", "other"]

    private static var fineHoverQuery: CSSMediaQuery { .raw("(hover:hover) and (pointer:fine)") }
    private static var narrowQuery: CSSMediaQuery { .screen && .maxWidth(40.rem) }

    static var sheet: AemiCSS.StyleSheet { servicesSheet + filterAndListSheet }

    private static var servicesSheet: AemiCSS.StyleSheet {
        StyleSheet {
            Layer(.overrides) {
                Rule(CatalogClasses.catalogServices) {
                    display(.grid)
                    gridTemplateColumns(.minmax(.zero, 1.fr), .minmax(.zero, 1.fr))
                    gap(ThemeVars.space3)
                    margin(.blockStart, -0.75.rem)
                    margin(.blockEnd, 1.75.rem)
                    Media(narrowQuery) { gridTemplateColumns(.minmax(.zero, 1.fr)) }
                }
                Rule(CatalogClasses.catalogService) {
                    display(.flex)
                    flexDirection(.column)
                    gap(0.35.rem)
                    padding(0.95.rem, 1.rem)
                    borderRadius(11.px)
                    border(1.px, .solid, ThemeVars.rule)
                    background(ThemeVars.surface)
                    textDecoration(.none)
                    transition("border-color", 140.ms, .ease)
                    Supports(.supportsCornerShape(.squircle)) {
                        cornerShape(.squircle)
                        borderRadius(14.px)
                    }
                    Media(fineHoverQuery) {
                        Hover { borderColor(ThemeVars.faint) }
                    }
                }
                Rule(CatalogClasses.catalogServiceTop) {
                    display(.flex)
                    justifyContent(.spaceBetween)
                    alignItems(.center)
                    fontSize(0.78.rem)
                    color(ThemeVars.muted)
                }
                Rule(CatalogClasses.catalogServiceTitle) {
                    display(.inlineFlex)
                    alignItems(.baseline)
                    fontFamily(ThemeVars.fontDisplay)
                    fontSize(1.05.rem)
                    fontWeight(.medium)
                    letterSpacing(-0.015.em)
                    color(ThemeVars.fg)
                }
                Rule(CatalogClasses.catalogServiceDesc) {
                    margin(.zero)
                    fontSize(0.8125.rem)
                    lineHeight(.unitless(1.45))
                    color(ThemeVars.muted)
                }
            }
        }
    }

    private static var filterAndListSheet: AemiCSS.StyleSheet {
        let wrap = CSSSelector.class(CatalogClasses.catalogWrap)
        let filters = CSSSelector.class(CatalogClasses.catalogFilters)
        let list = CSSSelector.class(CatalogClasses.catalogList)

        return StyleSheet {
            Layer(.overrides) {
                Rule(wrap > .element("input")) { CardLayoutStyles.hiddenRadioRule }
                Rule(filters) {
                    display(.flex)
                    flexWrap(.wrap)
                    gap(0.35.rem)
                    margin(.blockEnd, ThemeVars.space4)
                    Media(.print) { display(.none) }
                    Descendant(.element("label")) {
                        display(.inlineFlex)
                        alignItems(.center)
                        height(28.px)
                        padding(.inline, 11.px)
                        borderRadius(999.px)
                        border(1.px, .solid, ThemeVars.rule)
                        fontSize(0.78.rem)
                        fontWeight(.medium)
                        color(ThemeVars.muted)
                        cursor(.pointer)
                        transition(
                            .item(property: "color", duration: 140.ms),
                            .item(property: "border-color", duration: 140.ms),
                            .item(property: "background-color", duration: 140.ms)
                        )
                        Media(fineHoverQuery) {
                            Hover {
                                color(ThemeVars.fg)
                                borderColor(ThemeVars.faint)
                            }
                        }
                    }
                }
                for slug in filterSlugs {
                    let checked = CSSSelector.compound([.id("pl-\(slug)"), .pseudoClass("checked")])
                    Rule(((checked ~ filters) >> .attr("for", equals: "pl-\(slug)")), preserved: true) {
                        background(ThemeVars.fg)
                        color(ThemeVars.bg)
                        borderColor(ThemeVars.fg)
                    }
                    if slug != "all" {
                        Rule(
                            (checked ~ list) >> .compound([.element("li"), .not(.attr("data-lang", equals: slug))]),
                            preserved: true
                        ) { display(.none) }
                    }
                }
                Rule(list) {
                    custom("list-style-type", "\"\"")
                    margin(.zero)
                    padding(.zero)
                    display(.grid)
                    gridTemplateColumns(.minmax(.zero, 1.fr))
                    gap(0.12.rem)
                    Media(narrowQuery) { gap(.zero) }
                }
                Rule(CatalogClasses.catalogRow) {
                    ThemeStyleSheet.squircleRowHighlight
                    CardLayoutStyles.repoLedgerGridRule
                    position(.relative)
                    textDecoration(.none)
                    Media(narrowQuery) {
                        gridTemplateColumns(.minmax(.zero, 1.fr), .length(.auto))
                        gap(.row, 0.15.rem)
                        padding(.block, 0.6.rem)
                        padding(.inline, .zero)
                        margin(.inline, .zero)
                        Media(fineHoverQuery) {
                            padding(.inline, 0.55.rem)
                            margin(.inline, -0.55.rem)
                        }
                    }
                    Descendant(SiteClasses.repo) {
                        fontSize(0.95.rem)
                        fontWeight(.medium)
                        color(ThemeVars.fg)
                        overflow(.hidden)
                        textOverflow(.ellipsis)
                        whiteSpace(.nowrap)
                    }
                    Descendant(SiteClasses.about) {
                        minWidth(.zero)
                        fontSize(0.84.rem)
                        color(ThemeVars.muted)
                        overflow(.hidden)
                        textOverflow(.ellipsis)
                        whiteSpace(.nowrap)
                        Media(narrowQuery) {
                            gridColumn(.span(2))
                            whiteSpace(.normal)
                            overflow(.visible)
                        }
                    }
                    Descendant(SiteClasses.stars) {
                        justifySelf(.end)
                        fontSize(0.78.rem)
                        color(ThemeVars.muted)
                        fontVariantNumeric(.tabularNums)
                        whiteSpace(.nowrap)
                    }
                    Descendant(SiteClasses.capsule) {
                        set(SiteVars.capsule, 5.px)
                        width(42.px)
                        margin(.zero)
                        alignSelf(.center)
                        Media(narrowQuery) { display(.none) }
                    }
                }
                Media(narrowQuery) {
                    Rule(.class(CatalogClasses.catalogList) > (.element("li") + .element("li"))) {
                        position(.relative)
                        Before {
                            content(.string(""))
                            position(.absolute)
                            inset(.blockStart, 0.px)
                            inset(.inline, .zero)
                            height(1.px)
                            borderRadius(.zero)
                            background(ThemeVars.rule)
                            pointerEvents(.none)
                            transition("opacity", 140.ms, .ease)
                            Media(.raw("(prefers-reduced-motion:reduce)")) { transitionNone() }
                        }
                    }
                    Media(fineHoverQuery) {
                        Rule(
                            .list([
                                .class(CatalogClasses.catalogList) > .element("li").hover.before,
                                .class(CatalogClasses.catalogList) > (.element("li").hover + .element("li").before)
                            ])
                        ) { opacity(0) }
                    }
                }
            }
        }
    }
}
