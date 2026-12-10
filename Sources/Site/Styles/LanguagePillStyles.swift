internal import Esperluette

/// Styles for:
/// - Pure HTML/CSS 1:1 minimum-width segmented language capsules (zero inline `style` attrs, strict CSP)
/// - CV Open Source `L2-7c` concentric colored language-dot pills (`H=21px, d=7px, pad-L=7px, gap=5px, pad-R=9.5px`)
enum LanguagePillStyles {
    static var sheet: AemiCSS.StyleSheet { capsuleAndPillSheet + dynamicColorAndShareSheet }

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
                        .custom("align-self", "center")
                }
                // Concentric badge pill shared by CV language badges (L2-7c) and Archive/Writing tags
                .rule(.class(SiteClasses.langPill), .class(SiteClasses.tag)) {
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
                }
                .rule(.class(SiteClasses.langPill)) {
                    .padding(.inlineStart, .px(7))
                        .padding(.inlineEnd, .px(9.5))
                        .gap(.px(5))
                        .descendant(.class(SiteClasses.langDot)) {
                            .display(.block).width(.px(7)).height(.px(7)).borderRadius(.px(999)).flexNone()
                        }
                }
                .rule(.class(SiteClasses.tag)) {
                    .custom("align-self", "center")
                        .letterSpacing(.var(ThemeVars.trackSmall))
                        .padding(.inline, .px(8.5))
                }
            }
        }
    }

    private static var dynamicColorAndShareSheet: AemiCSS.StyleSheet {
        let colorRules = SiteContent.shared.languageColors
            .sorted { $0.key < $1.key }
            .map { lang, hex in
                AemiCSS.StyleSheet {
                    .layer(.overrides) {
                        .rule(.class(SiteClasses.languageColorClass(lang))) { .custom("background", hex) }
                    }
                }
            }
        let shareRules = (1 ... 100)
            .map { pct in
                AemiCSS.StyleSheet {
                    .layer(.overrides) {
                        .rule(.class(SiteClasses.shareWeightClass(pct))) { .custom("flex-grow", "\(pct)") }
                    }
                }
            }
        return (colorRules + shareRules).reduce(AemiCSS.StyleSheet {}) { $0 + $1 }
    }
}
