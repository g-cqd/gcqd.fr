internal import Esperluette

/// Styles for:
/// - Pure HTML/CSS 1:1 minimum-width segmented language capsules (zero inline `style` attrs, strict CSP)
/// - CV Open Source `L2-7c` concentric colored language-dot pills (`H=21px, d=7px, pad-L=7px, gap=5px, pad-R=9.5px`)
/// - Unified `21px` pill badges for Archive `FR` and Writing `Archived`
enum LanguagePillStyles {
    static var sheet: AemiCSS.StyleSheet {
        StyleSheet {
            Layer(.overrides) {
                Rule(SiteClasses.capsuleSeg) {
                    flexBasis(.zero)
                    minWidth(SiteVars.capsule)
                    height(100.pct)
                    borderRadius(1.px)
                    background(ThemeVars.faint)
                    FirstChild {
                        borderTopLeftRadius(999.px)
                        borderBottomLeftRadius(999.px)
                    }
                    LastChild {
                        borderTopRightRadius(999.px)
                        borderBottomRightRadius(999.px)
                    }
                }
                // Thin veil shown when a repository has no detected GitHub languages
                Rule(CardLayoutClasses.capsuleVeil) {
                    display(.block)
                    width(100.pct)
                    height(100.pct)
                    borderRadius(999.px)
                    background(.colorMix(in: .oklab, .var(ThemeVars.fg), 11, .transparent))
                    Media(.raw("(prefers-reduced-transparency:reduce)")) {
                        background(ThemeVars.rule)
                    }
                }
                Rule(SiteClasses.langPills) {
                    display(.inlineFlex)
                    gap(0.35.rem)
                    flexWrap(.wrap)
                    justifyContent(.end)
                    alignItems(.center)
                    alignSelf(.center)
                }
                Rule(SiteClasses.langPill, SiteClasses.tag) {
                    display(.inlineFlex)
                    alignItems(.center)
                    height(21.px)
                    fontSize(11.5.px)
                    fontWeight(.medium)
                    lineHeight(.unitless(1))
                    borderRadius(999.px)
                    color(ThemeVars.muted)
                    background(ThemeVars.bg)
                    border(1.px, .solid, ThemeVars.rule)
                    whiteSpace(.nowrap)
                }
                Rule(SiteClasses.langPill) {
                    padding(.inlineStart, 7.px)
                    padding(.inlineEnd, 9.5.px)
                    gap(5.px)
                }
                // Keep .lang-dot at (0,1,0) specificity BEFORE language color rules so .lang-swift etc. override var(--faint)
                Rule(SiteClasses.langDot) {
                    display(.block)
                    width(7.px)
                    height(7.px)
                    borderRadius(999.px)
                    background(ThemeVars.faint)
                    flexNone()
                }
                Rule(SiteClasses.tag) {
                    alignSelf(.center)
                    letterSpacing(ThemeVars.trackSmall)
                    padding(.inline, 8.5.px)
                }
                for (lang, hex) in SiteContent.shared.languageColors.sorted(by: { $0.key < $1.key }) {
                    Rule(SiteClasses.languageColorClass(lang)) {
                        background(.literal(hex))
                    }
                }
                for pct in 1 ... 100 {
                    Rule(SiteClasses.shareWeightClass(pct)) {
                        flexGrow(Double(pct))
                    }
                }
            }
        }
    }
}
