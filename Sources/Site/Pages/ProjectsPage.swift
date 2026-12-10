internal import Esperluette
internal import Foundation

struct ProjectsPage: Page {
    static let routePath = "/projects"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata {
        SitePageHelpers.personWithCatalogMetadata(
            title: SitePageHelpers.localizedPageTitle(.navProjects, locale: locale),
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
            SiteHeader()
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

            section {
                h2(id: "catalog-all") { Text(.navProjects) }.class(SiteClasses.visuallyHidden)
                SitePageHelpers.radioInputs(
                    name: "proj-lang",
                    ids: filters.map { "pl-\($0.slug)" },
                    defaultID: "pl-all"
                )
                div(.custom("role", "group")) {
                    for option in filters {
                        label(for: "pl-\(option.slug)") { option.label }
                    }
                }
                .class(CatalogClasses.catalogFilters)
                .ariaLabel(.localized(.projectsFilterLabel))
                .markdownSkip()
                ul {
                    for entry in ranked {
                        let repo = entry.repo
                        let bucket = Self.languageBucket(for: repo)
                        li(.data("lang", bucket)) {
                            a(href: repo.githubURL) {
                                span(repo.name).class(SiteClasses.repo)
                                span(repo.description).class(SiteClasses.about)
                                span {
                                    if let stars = repo.stars, stars > 0 {
                                        symbol("star.fill")
                                        " "
                                        Text(stars, format: .number)
                                    }
                                }
                                .class(SiteClasses.stars)
                                ProjectCard.languageCapsule(for: repo.languages)
                            }
                            .class(CatalogClasses.catalogRow)
                        }
                    }
                }
                .class(CatalogClasses.catalogList, ThemeClasses.plainList)
            }
            .class(CatalogClasses.catalogWrap)
            .ariaLabelledBy("catalog-all")
            SiteFooter(alternatePath: isFR ? "/projects" : "/fr/projects")
        }
    }

    private func serviceCard(
        eyebrow: LocalizedResource,
        badge: String,
        title: String,
        href: String,
        desc: LocalizedResource
    ) -> HTMLPhrasing {
        a(href: href) {
            span {
                span { Text(eyebrow) }
                span(badge).class(SiteClasses.tag)
            }
            .class(CatalogClasses.catalogServiceTop)
            span {
                title
                symbol("arrow.up.right")
            }
            .class(CatalogClasses.catalogServiceTitle)
            span { Text(desc) }.class(CatalogClasses.catalogServiceDesc)
        }
        .class(CatalogClasses.catalogService)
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
        let countStr = ranked.count.formatted(.number.locale(locale.foundationLocale))
        let allLabel = "\(L10n.string(.projectsFilterAll, locale: locale)) (\(countStr))"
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
}
