internal import Esperluette
internal import Foundation

enum SiteOpenGraph {
    private static let swiftOrange = [OpenGraphAccentSegment(color: "#F05138", share: 1.0)]

    static func cards(in context: SiteBuildContext, repos: [String: GitHubRepo]) -> [OpenGraphCardSpec] {
        let site = SiteContent.shared
        let brand = OpenGraphBrand(bold: site.ownerName, host: "gcqd.fr")
        let ogDir = "\(context.outputDirectory)/assets/og"
        let weekly = aggregateWeeklyCommits(repos: repos)

        return primaryCards(brand: brand, ogDir: ogDir, weekly: weekly)
            + cvCards(brand: brand, ogDir: ogDir)
            + postCards(brand: brand, ogDir: ogDir)
    }

    private static func aggregateWeeklyCommits(repos: [String: GitHubRepo]) -> [Int] {
        var weeks = Array(repeating: 0, count: 52)
        for repo in repos.values {
            guard let series = repo.weekly else { continue }
            for idx in 0 ..< min(52, series.count) {
                weeks[idx] += series[idx]
            }
        }
        return weeks
    }

    private static func formattedCommits(_ total: Int, locale: LocaleIdentifier) -> String? {
        guard total > 0 else { return nil }
        let full = L10n.string(.commitsYear(Int64(total)), locale: locale)
        let raw = "\(total)"
        let formatted = total.formatted(.number.locale(Locale(identifier: locale.code)))
        return full.replacingOccurrences(of: raw, with: formatted)
    }

    private static func primaryCards(
        brand: OpenGraphBrand,
        ogDir: String,
        weekly: [Int]
    ) -> [OpenGraphCardSpec] {
        let total = weekly.reduce(0, +)
        let homeCards = [LocaleIdentifier.english, .french]
            .map { locale in
                OpenGraphCardSpec(
                    outputPath: "\(ogDir)/home-\(locale.languageCode).png",
                    brand: brand,
                    title: L10n.string(.ogHomeTitle, locale: locale),
                    subtitle: L10n.string(.ogHomeSubtitle, locale: locale),
                    footer: L10n.string(.ogHomeFooter, locale: locale),
                    style: OpenGraphCardStyle(
                        footerTrailing: formattedCommits(total, locale: locale),
                        accentSegments: swiftOrange,
                        activitySeries: weekly
                    )
                )
            }
        return homeCards + [
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/archive.png",
                brand: brand,
                eyebrow: L10n.string(.secWriting, locale: .english),
                title: L10n.string(.navArchive, locale: .english),
                subtitle: L10n.string(.archiveIntro, locale: .english),
                footer: "2018–2024 · gcqd.fr/archive",
                accentSegments: swiftOrange
            )
        ]
    }

    private static func cvCards(brand: OpenGraphBrand, ogDir: String) -> [OpenGraphCardSpec] {
        let cv = CVContent.shared
        let layouts: [(slug: String, eyebrow: LocalizedResource, footer: LocalizedResource)] = [
            ("cv", .ogCvEyebrow, .ogCvFooter),
            ("cv-ats", .ogCvAtsEyebrow, .ogCvAtsFooter)
        ]
        return [LocaleIdentifier.english, .french]
            .flatMap { locale in
                layouts.map { layout in
                    OpenGraphCardSpec(
                        outputPath: "\(ogDir)/\(layout.slug)-\(locale.languageCode).png",
                        brand: brand,
                        eyebrow: L10n.string(layout.eyebrow, locale: locale),
                        title: cv.title.text(locale),
                        subtitle: cv.summary.text(locale),
                        footer: L10n.string(layout.footer, locale: locale),
                        accentSegments: swiftOrange
                    )
                }
            }
    }

    private static func postCards(brand: OpenGraphBrand, ogDir: String) -> [OpenGraphCardSpec] {
        SiteContent.shared.archivedPosts.map { post in
            let badge = L10n.string(.badgeArchived, locale: post.localeIdentifier)
            return OpenGraphCardSpec(
                outputPath: "\(ogDir)/\(post.ogSlug).png",
                brand: brand,
                eyebrow: "\(post.displayDate ?? post.date) · \(badge)",
                title: post.title,
                subtitle: post.description,
                footer: "gcqd.fr\(post.routePath)",
                accentSegments: swiftOrange
            )
        }
    }
}
