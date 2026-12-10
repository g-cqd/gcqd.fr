internal import Esperluette

struct CVExperience: Decodable, Sendable, Hashable {
    let org: String
    let url: LocalizedPair?
    let role: LocalizedPair
    let kind: LocalizedPair
    let start: String
    let end: String?
    let place: LocalizedPair?
    let points: [LocalizedPair]
}

struct CVEducation: Decodable, Sendable, Hashable {
    let org: String
    let url: String?
    let degree: LocalizedPair
    let start: String
    let end: String
    let place: LocalizedPair?
    let focus: LocalizedPair?
    let topics: LocalizedPair
}

struct CVNamedItem: Decodable, Sendable, Hashable {
    let name: String
    let when: LocalizedPair?
    let start: String?
    let detail: LocalizedPair
    let url: String?

    func formattedWhen(locale: LocaleIdentifier, ats: Bool) -> String {
        if let start {
            return DateDuration.formatSince(start, locale: locale, ats: ats)
        }
        return when?.text(locale) ?? ""
    }
}

struct CVKeyValue: Decodable, Sendable, Hashable {
    let key: LocalizedPair
    let value: LocalizedPair
}

struct CVContent: Decodable, Sendable {
    let title: LocalizedPair
    let location: LocalizedPair
    let summary: LocalizedPair
    let experience: [CVExperience]
    let education: [CVEducation]
    let skills: [CVKeyValue]
    let awards: [CVNamedItem]
    let involvement: [CVNamedItem]
    let languages: [CVKeyValue]
    let interests: LocalizedPair

    static let shared: CVContent = SiteContent.loadResource("cv")

    static func formatSpan(_ start: String, _ end: String?, locale: LocaleIdentifier, ats: Bool) -> String {
        if ats {
            let startText = DateDuration.formatYearMonth(start, locale: locale)
            guard let end else {
                let present = L10n.string(.datePresentAts, locale: locale)
                if let dur = DateDuration.elapsed(since: start, locale: locale) {
                    return "\(startText) - \(present) (\(dur))"
                }
                return "\(startText) - \(present)"
            }
            let endText = DateDuration.formatYearMonth(end, locale: locale)
            return "\(startText) - \(endText)"
        }
        let s = String(start.prefix(4))
        guard let end else {
            let base = "\(s) – \(L10n.string(.datePresent, locale: locale))"
            if let dur = DateDuration.elapsed(since: start, locale: locale) {
                return "\(base)\(Typography.separator(ats: false))\(dur)"
            }
            return base
        }
        let e = String(end.prefix(4))
        return s == e ? s : "\(s)–\(e)"
    }
}
