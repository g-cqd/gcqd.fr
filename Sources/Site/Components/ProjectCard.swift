internal import Esperluette
internal import Foundation

/// Typed GitHub preview card with Fritsch–Carlson monotone spline (`SVGNode`), star count,
/// Foundation locale-formatted bold commit count, and pure HTML/CSS 1:1 min-width segmented language capsule.
struct ProjectCard: ScopedView {
    let repo: GitHubRepo

    func body(in scope: RenderScope) -> some View {
        let locale = scope.effectiveLocaleIdentifier
        let weekly = repo.weekly ?? []
        let commits = weekly.reduce(0, +)
        let stars = repo.stars ?? 0

        return HTMLFlow.a(
            href: "https://github.com/\(repo.owner)/\(repo.name)",
            classes: .class(SiteClasses.card)
        ) {
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.cardTop)) {
                HTMLInteractiveSafe.span(classes: .class(SiteClasses.owner)) { repo.owner }
                if stars > 0 {
                    HTMLInteractiveSafe.span(classes: .class(SiteClasses.stars)) {
                        HTMLInteractiveSafe.symbol("star.fill")
                        Text(stars, format: .number)
                    }
                }
            }
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.repo)) { repo.name }
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.about)) { repo.description }
            if let spark = sparklineSVG(weekly: weekly) {
                HTMLInteractiveSafe.svg(spark)
            }
            if commits > 0 {
                let full = L10n.string(.commitsYear(Int64(commits)), locale: locale)
                let token = commits.formatted(.number.locale(locale.foundationLocale))
                let parts = full.components(separatedBy: token)
                HTMLInteractiveSafe.span(classes: .class(SiteClasses.facts)) {
                    if let before = parts.first, !before.isEmpty { before }
                    HTMLInteractiveSafe.b { Text(commits, format: .number) }
                    if parts.count > 1 { parts.dropFirst().joined(separator: token) }
                }
            }
            Self.languageCapsule(for: repo.languages)
        }
    }

    static func languageCapsule(for languages: [String: Int]) -> HTMLInteractiveSafe {
        let segs = languageSegments(from: languages)
        return span(.ariaHidden()) {
            if segs.isEmpty {
                span {}.class(CardLayoutClasses.capsuleVeil)
            } else {
                for seg in segs {
                    span {}
                        .classes(
                            SiteClasses.capsuleSeg,
                            SiteClasses.languageColorClass(seg.name),
                            SiteClasses.shareWeightClass(seg.weight)
                        )
                }
            }
        }
        .class(SiteClasses.capsule)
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
