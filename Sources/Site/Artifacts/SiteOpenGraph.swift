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

    private struct PrimaryCardInput {
        let file: String
        let eyebrow: String?
        let title: String
        let subtitle: String
        let footer: String
        let style: OpenGraphCardStyle
    }

    private static func primaryCards(
        brand: OpenGraphBrand,
        ogDir: String,
        weekly: [Int]
    ) -> [OpenGraphCardSpec] {
        let total = weekly.reduce(0, +)
        let specs: [PrimaryCardInput] =
            [LocaleIdentifier.english, .french]
            .flatMap { locale in
                let lang = locale.languageCode
                return [
                    PrimaryCardInput(
                        file: "home-\(lang).png",
                        eyebrow: nil,
                        title: L10n.string(.ogHomeTitle, locale: locale),
                        subtitle: L10n.string(.ogHomeSubtitle, locale: locale),
                        footer: L10n.string(.ogHomeFooter, locale: locale),
                        style: OpenGraphCardStyle(
                            footerTrailing: formattedCommits(total, locale: locale),
                            accentSegments: swiftOrange,
                            activitySeries: weekly
                        )
                    ),
                    PrimaryCardInput(
                        file: "projects-\(lang).png",
                        eyebrow: L10n.string(.navProjects, locale: locale),
                        title: L10n.string(.navProjects, locale: locale),
                        subtitle: L10n.string(.ogProjectsSubtitle, locale: locale),
                        footer: "gcqd.fr\(lang == "fr" ? "/fr" : "")/projects",
                        style: OpenGraphCardStyle(accentSegments: swiftOrange)
                    )
                ]
            } + [
                PrimaryCardInput(
                    file: "archive.png",
                    eyebrow: L10n.string(.secWriting, locale: .english),
                    title: L10n.string(.navArchive, locale: .english),
                    subtitle: L10n.string(.ogArchiveSubtitle, locale: .english),
                    footer: "gcqd.fr/archive",
                    style: OpenGraphCardStyle(accentSegments: swiftOrange)
                )
            ]
        return specs.map { spec in
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/\(spec.file)",
                brand: brand,
                eyebrow: spec.eyebrow,
                title: spec.title,
                subtitle: spec.subtitle,
                footer: spec.footer,
                style: spec.style
            )
        }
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
                        subtitle: "",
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
