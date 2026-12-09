internal import Esperluette

enum SiteOpenGraph {
    static func cards(in context: SiteBuildContext, repos: [String: GitHubRepo]) -> [OpenGraphCardSpec] {
        let site = SiteContent.shared
        let brand = OpenGraphBrand(bold: site.ownerName, host: "gcqd.fr")
        let ogDir = "\(context.outputDirectory)/assets/og"
        let segments = languageSegments(repos: repos)

        return primaryCards(brand: brand, ogDir: ogDir, segments: segments)
            + cvCards(brand: brand, ogDir: ogDir, segments: segments)
            + postCards(brand: brand, ogDir: ogDir)
    }

    private static func languageSegments(repos: [String: GitHubRepo]) -> [OpenGraphAccentSegment] {
        let site = SiteContent.shared
        var totals: [String: Int] = [:]
        for key in site.nowRepos {
            for (lang, bytes) in repos[key]?.languages ?? [:] { totals[lang, default: 0] += bytes }
        }
        let grandTotal = Double(max(1, totals.values.reduce(0, +)))
        return
            totals
            .sorted { $0.value > $1.value }
            .compactMap { lang, bytes in
                let share = Double(bytes) / grandTotal
                guard share >= 0.03 else { return nil }
                return OpenGraphAccentSegment(color: site.languageColors[lang] ?? "#9a9a9a", share: share)
            }
    }

    private static func primaryCards(
        brand: OpenGraphBrand,
        ogDir: String,
        segments: [OpenGraphAccentSegment]
    ) -> [OpenGraphCardSpec] {
        let homeCards = [LocaleIdentifier.english, .french]
            .map { locale in
                OpenGraphCardSpec(
                    outputPath: "\(ogDir)/home-\(locale.languageCode).png",
                    brand: brand,
                    title: L10n.string(.ogHomeTitle, locale: locale),
                    subtitle: L10n.string(.ogHomeSubtitle, locale: locale),
                    footer: L10n.string(.ogHomeFooter, locale: locale),
                    accentSegments: segments
                )
            }
        return homeCards + [
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/archive.png",
                brand: brand,
                eyebrow: L10n.string(.secWriting, locale: .english),
                title: L10n.string(.navArchive, locale: .english),
                subtitle: L10n.string(.archiveIntro, locale: .english),
                footer: "2018–2024 · gcqd.fr/archive"
            )
        ]
    }

    private static func cvCards(
        brand: OpenGraphBrand,
        ogDir: String,
        segments: [OpenGraphAccentSegment]
    ) -> [OpenGraphCardSpec] {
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
                        accentSegments: segments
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
                footer: "gcqd.fr\(post.routePath)"
            )
        }
    }
}
