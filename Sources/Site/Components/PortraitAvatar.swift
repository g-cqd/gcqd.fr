internal import Esperluette

@CSSTokens("avatar-header", "avatar-about", "cv-hero")
enum PortraitClasses {}

/// Face-centered Display P3 portrait rendered as a progressive `<picture>`
/// (JXL d=0.5 → AVIF 10-bit q=68 → WebP q=90 → Progressive JPEG q=90, all SSIM >= 0.95).
enum PortraitAvatar {
    private static let basePath = "/assets/images/avatar"
    private static let widths = [96, 192, 512]
    private static let fallbackSrcset = widths.map { "\(basePath)-\($0).jpg \($0)w" }.joined(separator: ", ")
    private static let sources: [PictureSource] = [
        PictureSource(codec: .jxl, basePath: basePath, widths: widths),
        PictureSource(codec: .avif, basePath: basePath, widths: widths),
        PictureSource(codec: .webp, basePath: basePath, widths: widths)
    ]

    /// H1 `24px` circular avatar with subtle `1px` hairline for the Home header brand link.
    static func header() -> HTMLInteractiveSafe {
        picture(
            sources: sources,
            fallbackSrc: "\(basePath)-96.jpg",
            fallbackSrcset: fallbackSrcset,
            sizes: "24px",
            alt: "",
            width: 24,
            height: 24,
            classes: .class(PortraitClasses.avatarHeader),
            fetchPriority: "high"
        )
    }

    /// A1 `76px` leading-left squircle portrait (`border-radius: 22px; corner-shape: squircle`) for `/about`.
    static func about(ownerName: String) -> HTMLInteractiveSafe {
        picture(
            sources: sources,
            fallbackSrc: "\(basePath)-192.jpg",
            fallbackSrcset: fallbackSrcset,
            sizes: "76px",
            alt: .verbatim(ownerName),
            width: 76,
            height: 76,
            classes: .class(PortraitClasses.avatarAbout),
            fetchPriority: "high"
        )
    }

    static var styleSheet: AemiCSS.StyleSheet {
        let ring = "0 0 0 1px light-dark(rgb(0 0 0/.11),rgb(255 255 255/.16))"
        let narrow = CSSMediaQuery.screen && .maxWidth(34.rem)
        return StyleSheet {
            Layer(.overrides) {
                Rule(PortraitClasses.avatarHeader, PortraitClasses.avatarAbout) {
                    display(.inlineBlock)
                    overflow(.hidden)
                    flexNone()
                    boxShadow(ring)
                    Descendant(.element("img")) {
                        display(.block)
                        width(100.pct)
                        height(100.pct)
                        custom("object-fit", "cover")
                    }
                }
                Rule(PortraitClasses.avatarHeader) {
                    width(24.px)
                    height(24.px)
                    borderRadius(999.px)
                    margin(.inlineEnd, 0.5.rem)
                }
                Rule(PortraitClasses.cvHero) {
                    display(.flex)
                    alignItems(.center)
                    gap(1.15.rem)
                    margin(.blockEnd, ThemeVars.space4)
                    Media(narrow) {
                        alignItems(.start)
                        gap(0.9.rem)
                    }
                    Descendant(CVClasses.cvTitle) { margin(.blockEnd, .zero) }
                }
                Rule(PortraitClasses.avatarAbout) {
                    width(76.px)
                    height(76.px)
                    borderRadius(20.px)
                    Supports(.supportsCornerShape(.squircle)) {
                        cornerShape(.squircle)
                        borderRadius(22.px)
                    }
                    Media(narrow) {
                        width(64.px)
                        height(64.px)
                        borderRadius(17.px)
                        Supports(.supportsCornerShape(.squircle)) {
                            cornerShape(.squircle)
                            borderRadius(19.px)
                        }
                    }
                }
            }
        }
    }
}
