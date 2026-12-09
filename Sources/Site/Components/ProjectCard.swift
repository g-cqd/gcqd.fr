internal import Esperluette
internal import Foundation

/// Typed GitHub preview card with Fritsch–Carlson monotone spline (`SVGNode`), Foundation
/// locale-formatted bold commit count, monospace release tag, and hugged SVG language capsule.
struct ProjectCard: ScopedView {
    let key: String
    let repo: GitHubRepo

    func body(in scope: RenderScope) -> some View {
        let locale = scope.effectiveLocaleIdentifier
        let isFR = locale.languageCode == "fr"
        let desc =
            !isFR && !repo.description.isEmpty
            ? repo.description
            : (SiteContent.shared.shortDescriptions[key]?.text(locale) ?? repo.description)
        let weekly = repo.weekly ?? []
        let commits = weekly.reduce(0, +)
        let suffix: String =
            if isFR {
                commits == 1 ? " commit cette année" : " commits cette année"
            } else {
                commits == 1 ? " commit this year" : " commits this year"
            }

        return HTMLFlow.a(
            href: "https://github.com/\(repo.owner)/\(repo.name)",
            classes: .class(SiteClasses.card)
        ) {
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.owner)) { "\(repo.owner)/" }
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.repo)) { repo.name }
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.about)) { desc }
            if let spark = sparklineSVG(weekly: weekly) {
                HTMLInteractiveSafe.svg(spark)
            }
            HTMLInteractiveSafe.span(classes: .class(SiteClasses.facts)) {
                if let rel = repo.release {
                    HTMLInteractiveSafe.span(classes: .class(SiteClasses.mono)) { rel }
                }
                if commits > 0 {
                    HTMLInteractiveSafe.span {
                        HTMLInteractiveSafe.b { Text(commits, format: .number) }
                        suffix
                    }
                }
            }
            if let cap = capsuleSVG(languages: repo.languages) {
                HTMLInteractiveSafe.svg(cap)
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

    private func capsuleSVG(languages: [String: Int]) -> SVGNode? {
        let total = Double(max(1, languages.values.reduce(0, +)))
        let filtered =
            languages
            .sorted { $0.value > $1.value }
            .compactMap { name, bytes -> (String, Double)? in
                let share = Double(bytes) / total
                return share >= 0.03 ? (name, share) : nil
            }
        guard !filtered.isEmpty else { return nil }
        let keptTotal = filtered.reduce(0.0) { $0 + $1.1 }
        let gap = 0.45
        let usable = max(1.0, 100.0 - gap * Double(max(0, filtered.count - 1)))
        var cursor = 0.0
        var rects: [SVGNode] = []
        for (idx, item) in filtered.enumerated() {
            let width = (item.1 / keptTotal) * usable
            let color = SiteContent.shared.languageColors[item.0] ?? "#9a9a9a"
            rects.append(SVGNode.rect(x: cursor, y: 0, width: width, height: 4, fill: color))
            cursor += width + (idx + 1 < filtered.count ? gap : 0)
        }
        return SVGNode.svg(
            viewBox: SVGViewBox(width: 100, height: 4),
            preserveAspectRatio: .stretch,
            classes: .class(SiteClasses.capsule),
            ariaHidden: true
        ) {
            rects
        }
    }
}
