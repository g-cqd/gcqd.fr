/// Typographic separators shared by pages that render the same data for people and for machines.
enum Typography {
    /// `" · "` with a non-breaking space before the dot, so a wrapped line can start after the dot but
    /// never with it.
    static let separator = "\u{00A0}· "

    /// Plain `" · "` for outputs that machines read (ATS page, text and JSON exports, `<title>`s): some
    /// parsers do not treat U+00A0 as whitespace.
    static let plainSeparator = " · "

    static func separator(ats: Bool) -> String { ats ? plainSeparator : separator }
}
