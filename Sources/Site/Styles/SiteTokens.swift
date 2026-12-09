internal import Esperluette

@CSSTokens(
    "lede",
    "rows",
    "row",
    "desc",
    "meta",
    "tag",
    "rail-wrap",
    "rail-head",
    "rail-actions",
    "layout-switch",
    "card",
    "card-top",
    "owner",
    "repo",
    "about",
    "facts",
    "facts-unit",
    "stars",
    "mono",
    "section-note",
    "lang-pills",
    "lang-pill",
    "lang-dot",
    "capsule-seg",
    "visually-hidden"
)
enum SiteClasses {
    static let spark = CSSClass("spark", preserveName: true)
    static let capsule = CSSClass("capsule", preserveName: true)
    static let prose = CSSClass("prose", preserveName: true)
    static let sym = CSSClass("sym", preserveName: true)

    static func languageColorClass(_ language: String) -> CSSClass {
        let slug =
            language.lowercased()
            .map { ch -> String in
                switch ch {
                    case "+": "p"
                    case "#": "sharp"
                    case "a" ... "z", "0" ... "9": String(ch)
                    default: "-"
                }
            }
            .joined()
        return CSSClass("lang-\(slug)")
    }

    static func shareWeightClass(_ pct: Int) -> CSSClass {
        CSSClass("w-\(max(1, min(100, pct)))")
    }
}

enum SiteVars {
    static let pad = CSSVariable<CSSLength>(#cssVar("--pad"))
    static let hug = CSSVariable<CSSLength>(#cssVar("--hug"))
    static let capsule = CSSVariable<CSSLength>(#cssVar("--capsule"))
    static let cardR = CSSVariable<CSSLength>(#cssVar("--card-r"))
}
