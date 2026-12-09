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
        let segments = languageSegments(from: repo.languages)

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
                let token = "\(commits)"
                let parts = full.components(separatedBy: token)
                HTMLInteractiveSafe.span(classes: .class(SiteClasses.facts), .title(.verbatim(full))) {
                    if let before = parts.first, !before.isEmpty {
                        HTMLInteractiveSafe.span(classes: .class(SiteClasses.factsUnit)) { before }
                    }
                    HTMLInteractiveSafe.b { Text(commits, format: .number) }
                    if parts.count > 1 {
                        HTMLInteractiveSafe.span(classes: .class(SiteClasses.factsUnit)) {
                            parts.dropFirst().joined(separator: token)
                        }
                    }
                }
            }
            if !segments.isEmpty {
                HTMLInteractiveSafe.span(classes: .class(SiteClasses.capsule), .ariaHidden()) {
                    for seg in segments {
                        HTMLInteractiveSafe.span(
                            classes: ClassList([
                                .cssClass(SiteClasses.capsuleSeg),
                                .cssClass(SiteClasses.languageColorClass(seg.name)),
                                .cssClass(SiteClasses.shareWeightClass(seg.weight))
                            ])
                        ) {}
                    }
                }
            }
        }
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

    private func languageSegments(from languages: [String: Int]) -> [LanguageSegment] {
        let total = Double(max(1, languages.values.reduce(0, +)))
        let ordered =
            languages
            .sorted { $0.value > $1.value }
            .prefix(4)
            .compactMap { name, bytes -> (String, Double)? in
                let share = Double(bytes) / total
                return share >= 0.01 ? (name, share) : nil
            }
        guard !ordered.isEmpty else { return [] }
        let keptTotal = ordered.reduce(0.0) { $0 + $1.1 }
        return ordered.map { name, share in
            LanguageSegment(name: name, weight: max(1, Int(((share / keptTotal) * 100.0).rounded())))
        }
    }
}
