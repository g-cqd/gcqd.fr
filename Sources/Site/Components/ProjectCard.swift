internal import Esperluette
internal import Foundation

/// Typed GitHub preview card with Fritsch–Carlson monotone spline (`SVGNode`), star count,
/// Foundation locale-formatted bold commit count, and pure HTML/CSS 1:1 min-width segmented language capsule.
struct ProjectCard: View {
    let repo: GitHubRepo
    @Environment(\.localeIdentifier) private var locale

    var body: some View {
        let weekly = repo.weekly ?? []
        let commits = weekly.reduce(0, +)
        let stars = repo.stars ?? 0

        a(href: "https://github.com/\(repo.owner)/\(repo.name)") {
            span {
                span(repo.owner).class(SiteClasses.owner)
                if stars > 0 {
                    span {
                        symbol("star.fill")
                        Text(stars, format: .number)
                    }
                    .class(SiteClasses.stars)
                }
            }
            .class(SiteClasses.cardTop)
            span(repo.name).class(SiteClasses.repo)
            span(repo.description).class(SiteClasses.about)
            if let spark = sparklineSVG(weekly: weekly) {
                spark
            }
            if commits > 0 {
                let full = L10n.string(.commitsYear(Int64(commits)), locale: locale)
                let token = commits.formatted(.number.locale(locale.foundationLocale))
                let parts = full.components(separatedBy: token)
                span {
                    if let before = parts.first, !before.isEmpty { before }
                    b { Text(commits, format: .number) }
                    if parts.count > 1 { parts.dropFirst().joined(separator: token) }
                }
                .class(SiteClasses.facts)
            }
            Self.languageCapsule(for: repo.languages)
        }
        .class(SiteClasses.card)
    }

    static func languageCapsule(for languages: [String: Int]) -> HTMLInteractiveSafe {
        let segs = languageSegments(from: languages)
        return span {
            if segs.isEmpty {
                span {}.class(CardLayoutClasses.capsuleVeil)
            } else {
                for seg in segs {
                    span {}
                        .class(
                            SiteClasses.capsuleSeg,
                            SiteClasses.languageColorClass(seg.name),
                            SiteClasses.shareWeightClass(seg.weight)
                        )
                }
            }
        }
        .class(SiteClasses.capsule)
        .ariaHidden()
    }

    private func sparklineSVG(weekly: [Int]) -> SVGNode? {
        guard let d = SVGPath.monotoneArea(values: weekly) else { return nil }
        return SVGNode.svg(
            viewBox: SVGViewBox(width: 100, height: 32),
            preserveAspectRatio: .stretch,
            classes: .class(SiteClasses.spark),
            ariaHidden: true
        ) {
            SVGNode.path(d: d, fill: "currentColor")
        }
    }

    private struct LanguageSegment {
        let name: String
        let weight: Int
    }

    private static let minLanguageShare = 0.03

    private static func languageSegments(from languages: [String: Int]) -> [LanguageSegment] {
        let total = Double(max(1, languages.values.reduce(0, +)))
        let ordered =
            languages
            .sorted { $0.value > $1.value }
            .prefix(4)
            .compactMap { name, bytes -> (String, Double)? in
                let share = Double(bytes) / total
                return share >= minLanguageShare ? (name, share) : nil
            }
        guard !ordered.isEmpty else { return [] }
        let keptTotal = ordered.reduce(0.0) { $0 + $1.1 }
        return ordered.map { name, share in
            LanguageSegment(name: name, weight: max(1, Int(((share / keptTotal) * 100.0).rounded())))
        }
    }
}
