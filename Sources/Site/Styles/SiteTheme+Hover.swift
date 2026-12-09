internal import Esperluette

extension SiteTheme {
    /// Unified 3-tier hover taxonomy for `gcqd.fr`:
    /// - Tight word/phrase squircle `::after` pills on linked `.org` (`a.org` only), `.section-note a`,
    ///   `.rail-head a`, and non-obfuscated `.cv-contact a` (never touching `.obf-text::after`).
    /// - W1 `box-decoration-break: clone` per-line prose pills on `.lede a`, `.prose a`, `.points a`.
    /// - Full-width squircle row highlight on `.row` and `.named-link` (only rows with links + trailing text).
    static var hoverTaxonomySheet: AemiCSS.StyleSheet {
        let nonObfContactLink =
            CSSSelector.class(CVClasses.cvContact)
            >> .compound([.element("a"), .not(.class(.preserved("obf-text")))])
        let linkedOrg = CSSSelector.compound([.element("a"), .class(CVClasses.org)])
        return ThemeStyleSheet.squirclePillRules(
            for: [
                .class(SiteClasses.sectionNote) >> .element("a"),
                .class(SiteClasses.railHead) >> .element("a"),
                linkedOrg,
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
}
