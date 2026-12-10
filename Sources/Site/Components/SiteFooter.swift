internal import Esperluette

@CSSTokens("site-footer", "site-footer-links", "site-footer-meta")
enum SiteFooterClasses {}

/// Two-row Swiss footer mirroring `aemi.studio`: navigation links on the left
/// (`Projects · About · Archive · GitHub`) and L7 flag-and-name locale switcher on the right.
struct SiteFooter: View {
    let alternatePath: String
    @Environment(\.route) private var route
    @Environment(\.localeIdentifier) private var locale

    var body: some View {
        footer {
            div {
                a(href: route.href("/projects")) { Text(.navProjects) }
                a(href: route.href("/about")) { Text(.navAbout) }
                a(href: "/archive") { Text(.navArchive) }
                a("GitHub", href: "https://github.com/g-cqd")
            }
            .class(SiteFooterClasses.siteFooterLinks)
            div {
                SiteLocaleSwitcher.englishFrench(
                    currentLocale: locale,
                    currentPath: route.path,
                    alternatePath: alternatePath,
                    frenchFlag: .franceNavy
                )
            }
            .class(SiteFooterClasses.siteFooterMeta)
        }
        .class(SiteFooterClasses.siteFooter)
    }

    static var styleSheet: StyleSheet {
        let narrow = CSSMediaQuery.screen && .maxWidth(40.rem)
        return StyleSheet {
            Layer(.overrides) {
                Rule(SiteFooterClasses.siteFooter) {
                    margin(.blockStart, ThemeVars.space7)
                    padding(.blockStart, ThemeVars.space4)
                    border(.blockStart, 1.px, .solid, ThemeVars.rule)
                    display(.flex)
                    flexWrap(.wrap)
                    justifyContent(.spaceBetween)
                    alignItems(.center)
                    gap(.var(ThemeVars.space2), .var(ThemeVars.space4))
                    fontSize(0.8125.rem)
                    color(ThemeVars.muted)
                    Media(.print) { display(.none) }
                    Media(narrow) {
                        display(.grid)
                        gridTemplateColumns(.minmax(.zero, 1.fr))
                        padding(.blockStart, ThemeVars.space3)
                        gap(ThemeVars.space3)
                    }
                    Descendant(.element("a")) {
                        textDecoration(.none)
                        transition("color", 140.ms, .ease)
                        Hover { color(ThemeVars.fg) }
                    }
                }
                Rule(SiteFooterClasses.siteFooterLinks) {
                    display(.flex)
                    flexWrap(.wrap)
                    alignItems(.center)
                    gap(0.35.rem, .var(ThemeVars.space4))
                }
                Rule(SiteFooterClasses.siteFooterMeta) {
                    display(.flex)
                    flexWrap(.wrap)
                    alignItems(.center)
                    gap(0.35.rem, .var(ThemeVars.space4))
                    Media(narrow) {
                        padding(.blockStart, ThemeVars.space3)
                        border(.blockStart, 1.px, .solid, ThemeVars.rule)
                        justifyContent(.start)
                        Descendant(LocaleNavigationClasses.esLocaleSwitch) {
                            margin(.inlineStart, -7.px)
                            margin(.inlineEnd, .zero)
                        }
                    }
                }
            }
        }
    }
}
