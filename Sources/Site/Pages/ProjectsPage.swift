internal import Esperluette
internal import Foundation

struct ProjectsPage: Page {
    static let routePath = "/projects"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata {
        SitePageHelpers.personWithCatalogMetadata(
            title: "\(L10n.string(.navProjects, locale: locale)) · \(SiteContent.shared.ownerName)",
            description: L10n.string(.metaProjectsDescription, locale: locale),
            ogSlug: "projects",
            locale: locale,
            repos: repos
        )
    }

    private struct FilterOption {
        let slug: String
        let label: String
        let isDefault: Bool
    }

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let ranked = SiteContent.rankedRepos(from: repos)
        let filters = Self.filterOptions(for: ranked, locale: locale)

        SiteShell {
            SiteHeader(alternatePath: isFR ? "/projects" : "/fr/projects")
        } content: {
            h1 { Text(.navProjects) }
            p { Text(.projectsLede) }.class(SiteClasses.lede)

            div {
                serviceCard(
                    eyebrow: .projectsLiveService,
                    badge: "MCP · API",
                    title: "apple-docs.everest.mt",
                    href: "https://apple-docs.everest.mt",
                    desc: .projectsAppleDocsDesc
                )
                serviceCard(
                    eyebrow: .projectsAppStudio,
                    badge: "iOS · macOS",
                    title: "aemi.studio",
                    href: "https://aemi.studio",
                    desc: .projectsAemiStudioDesc
                )
            }
            .class(CatalogClasses.catalogServices)

            section(.aria(.labelledby, "catalog-all")) {
                h2(id: "catalog-all") { Text(.navProjects) }.class(SiteClasses.visuallyHidden)
                SitePageHelpers.radioInputs(
                    name: "proj-lang",
                    ids: filters.map { "pl-\($0.slug)" },
                    defaultID: "pl-all"
                )
                div {
                    for option in filters {
                        label(for: "pl-\(option.slug)") { option.label }
                    }
                }
                .class(CatalogClasses.catalogFilters)
                .attr(.custom("role", "group"))
                .ariaLabel(.localized(.projectsFilterLabel))
                .markdownSkip()
                ul(classes: .class(CatalogClasses.catalogList), .role(.list)) {
                    for entry in ranked {
                        let repo = entry.repo
                        let bucket = Self.languageBucket(for: repo)
                        let segs = Self.languageSegments(for: repo.languages)
                        li(.data("lang", bucket)) {
                            a(href: repo.githubURL, classes: .class(CatalogClasses.catalogRow)) {
                                span { repo.name }.class(SiteClasses.repo)
                                span { repo.description }.class(SiteClasses.about)
                                span {
                                    if let stars = repo.stars, stars > 0 {
                                        symbol("star.fill")
                                        " "
                                        Text(stars, format: .number)
                                    }
                                }
                                .class(SiteClasses.stars)
                                if !segs.isEmpty {
                                    span(.ariaHidden()) {
                                        for seg in segs {
                                            span {}
                                                .classes(
                                                    SiteClasses.capsuleSeg,
                                                    SiteClasses.languageColorClass(seg.lang),
                                                    SiteClasses.shareWeightClass(seg.percent)
                                                )
                                        }
                                    }
                                    .class(SiteClasses.capsule)
                                }
                            }
                        }
                    }
                }
            }
            .class(CatalogClasses.catalogWrap)
        }
    }

    private func serviceCard(
        eyebrow: LocalizedResource,
        badge: String,
        title: String,
        href: String,
        desc: LocalizedResource
    ) -> HTMLPhrasing {
        a(href: href, classes: .class(CatalogClasses.catalogService)) {
            span {
                span { Text(eyebrow) }
                span { badge }.class(SiteClasses.tag)
            }
            .class(CatalogClasses.catalogServiceTop)
            span {
                title
                symbol("arrow.up.right")
            }
            .class(CatalogClasses.catalogServiceTitle)
            span { Text(desc) }.class(CatalogClasses.catalogServiceDesc)
        }
    }

    private static func languageBucket(for repo: GitHubRepo) -> String {
        switch repo.primaryLanguage?.lowercased() {
            case "swift": "swift"
            case "shell": "shell"
            case "typescript", "javascript": "typescript"
            case "python": "python"
            default: "other"
        }
    }

    private static func filterOptions(
        for ranked: [(key: String, repo: GitHubRepo)],
        locale: LocaleIdentifier
    ) -> [FilterOption] {
        var counts: [String: Int] = [:]
        for entry in ranked {
            counts[languageBucket(for: entry.repo), default: 0] += 1
        }
        let allLabel = "\(L10n.string(.projectsFilterAll, locale: locale)) (\(ranked.count))"
        var out = [FilterOption(slug: "all", label: allLabel, isDefault: true)]
        let specs: [(String, String)] = [
            ("swift", "Swift"),
            ("shell", "Shell"),
            ("typescript", "TypeScript"),
            ("python", "Python"),
            ("other", L10n.string(.projectsFilterOther, locale: locale))
        ]
        for (slug, name) in specs where (counts[slug] ?? 0) > 0 {
            out.append(FilterOption(slug: slug, label: name, isDefault: false))
        }
        return out
    }

    private static func languageSegments(for languages: [String: Int]) -> [(lang: String, percent: Int)] {
        let total = languages.values.reduce(0, +)
        guard total > 0 else { return [] }
        return languages.sorted { $0.value > $1.value }.prefix(4)
            .map { lang, bytes in
                let pct = max(1, min(100, Int((Double(bytes) * 100.0 / Double(total)).rounded())))
                return (lang, pct)
            }
    }
}
