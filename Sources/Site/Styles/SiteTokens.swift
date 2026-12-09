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
    "card",
    "owner",
    "repo",
    "about",
    "facts",
    "stars",
    "mono",
    "section-note",
    "visually-hidden"
)
enum SiteClasses {
    static let spark = CSSClass("spark", preserveName: true)
    static let capsule = CSSClass("capsule", preserveName: true)
    static let prose = CSSClass("prose", preserveName: true)
    static let sym = CSSClass("sym", preserveName: true)
}

enum SiteVars {
    static let pad = CSSVariable<CSSLength>(#cssVar("--pad"))
    static let hug = CSSVariable<CSSLength>(#cssVar("--hug"))
    static let capsule = CSSVariable<CSSLength>(#cssVar("--capsule"))
    static let capsuleGap = CSSVariable<CSSLength>(#cssVar("--capsule-gap"))
    static let cardR = CSSVariable<CSSLength>(#cssVar("--card-r"))
}
