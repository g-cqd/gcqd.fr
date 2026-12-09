internal import Esperluette

enum SiteOpenGraph {
    private struct CVCardVariant {
        let slug: String
        let eyebrow: String
        let locale: LocaleIdentifier
        let footer: String
    }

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
        [
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/home-en.png",
                brand: brand,
                title: "iOS Engineer & Swift Tooling",
                subtitle: "Swift across iOS and macOS, developer tools, static analysis and interface design.",
                footer: "Aachen, Germany · Maintastic · Aemi Studio",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/home-fr.png",
                brand: brand,
                title: "Ingénieur iOS & outils Swift",
                subtitle: "Swift sur iOS et macOS, outils de développement, analyse statique et design d’interface.",
                footer: "Aix-la-Chapelle · Maintastic · Aemi Studio",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/archive.png",
                brand: brand,
                eyebrow: "Writing",
                title: "Archive",
                subtitle: "Older articles kept at their original URLs, plus earlier web projects.",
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
        let variants = [
            CVCardVariant(
                slug: "cv-en",
                eyebrow: "Curriculum Vitae",
                locale: .english,
                footer: "Aachen, Germany · PDF, ATS, TXT & JSON Resume"
            ),
            CVCardVariant(
                slug: "cv-fr",
                eyebrow: "Curriculum Vitae",
                locale: .french,
                footer: "Aix-la-Chapelle · PDF, ATS, TXT & JSON Resume"
            ),
            CVCardVariant(
                slug: "cv-ats-en",
                eyebrow: "ATS Resume",
                locale: .english,
                footer: "Single-column plain ATS format · gcqd.fr/cv/ats"
            ),
            CVCardVariant(
                slug: "cv-ats-fr",
                eyebrow: "CV (format ATS)",
                locale: .french,
                footer: "Format ATS simple colonne · gcqd.fr/fr/cv/ats"
            )
        ]
        return variants.map { variant in
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/\(variant.slug).png",
                brand: brand,
                eyebrow: variant.eyebrow,
                title: cv.title.text(variant.locale),
                subtitle: cv.summary.text(variant.locale),
                footer: variant.footer,
                accentSegments: segments
            )
        }
    }

    private static func postCards(brand: OpenGraphBrand, ogDir: String) -> [OpenGraphCardSpec] {
        SiteContent.shared.archivedPosts.map { post in
            let eyebrow = "\(post.displayDate ?? post.date) · \(post.locale == "fr" ? "Archivé" : "Archived")"
            return OpenGraphCardSpec(
                outputPath: "\(ogDir)/\(post.ogSlug).png",
                brand: brand,
                eyebrow: eyebrow,
                title: post.title,
                subtitle: post.description,
                footer: "gcqd.fr\(post.routePath)"
            )
        }
    }
}
