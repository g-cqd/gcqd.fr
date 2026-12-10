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

    private static func squircleBox(size: CSSLength, fallbackRadius: CSSLength, squircleRadius: CSSLength)
        -> CSSRuleItem
    {
        CSSRuleItem.width(size)
            .height(size)
            .borderRadius(fallbackRadius)
            .supports(.supportsCornerShape(.squircle)) {
                cornerShape(.squircle)
                borderRadius(squircleRadius)
            }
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
                    display(.grid)
                    gridTemplateColumns(.length(.auto), .minmax(.zero, 1.fr))
                    gap(.column, 1.15.rem)
                    gap(.row, 0.25.rem)
                    alignItems(.center)
                    margin(.blockEnd, ThemeVars.space4)
                    Media(narrow) {
                        gap(.column, 0.75.rem)
                        gap(.row, 0.55.rem)
                    }
                    Descendant(CVClasses.cvTitle) {
                        margin(.zero)
                        Media(narrow) { custom("grid-column", "1 / -1") }
                    }
                }
                Rule(PortraitClasses.avatarAbout) {
                    custom("grid-row", "1 / 3")
                    squircleBox(size: 76.px, fallbackRadius: 20.px, squircleRadius: 22.px)
                    Media(narrow) {
                        custom("grid-row", "1")
                        squircleBox(size: 42.px, fallbackRadius: 13.px, squircleRadius: 15.px)
                    }
                }
            }
        }
    }
}
