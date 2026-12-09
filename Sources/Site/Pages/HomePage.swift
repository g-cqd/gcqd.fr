internal import Esperluette

struct HomePage: Page {
    static let routePath = "/"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata {
        let isFR = locale.languageCode == "fr"
        return SitePageHelpers.personMetadata(
            title: SiteContent.shared.ownerName,
            description: isFR
                ? "Ingénieur iOS. Swift, iOS et macOS, outils de développement et design d’interface."
                : "iOS engineer working in Swift across iOS, macOS, developer tools and interface design.",
            ogSlug: "home",
            locale: locale
        )
    }

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let site = SiteContent.shared
        let workRows = site.work.map { item in
            LedgerRowItem(
                href: item.url.text(locale),
                label: item.org,
                detail: item.role.text(locale),
                meta: CVContent.formatSpan(item.start, item.end, locale: locale, ats: false)
            )
        }
        let appRows = site.appsAndSystems.map {
            LedgerRowItem(href: $0.url, label: $0.name, detail: $0.desc.text(locale))
        }
        let socialRows = site.socials.map {
            LedgerRowItem(href: $0.url, label: $0.name, detail: $0.handle, relMe: $0.isMe)
        }

        SiteShell {
            SiteHeader(alternatePath: isFR ? "/" : "/fr/")
        } content: {
            HTMLFlow.h1(classes: .class(SiteClasses.visuallyHidden)) { site.ownerName }
            HTMLFlow.p(classes: .class(SiteClasses.lede)) { Text(.bioMain) }

            HTMLFlow.section(classes: .class(SiteClasses.railWrap), .aria(.labelledby, "now")) {
                HTMLFlow.div(classes: .class(SiteClasses.railHead)) {
                    HTMLFlow.h2(id: "now") { Text(.secNow) }
                    HTMLFlow.a(href: "https://github.com/g-cqd") {
                        Text(.actionAllGithub)
                        HTMLInteractiveSafe.symbol("arrow.up.right")
                    }
                }
                SiteScrollRail(label: isFR ? "Projets en cours" : "Projects in progress") {
                    HTMLListItems.forEach(site.nowRepos) { key in
                        if let repo = repos[key] {
                            HTMLListItems.li { ProjectCard(key: key, repo: repo) }
                        }
                    }
                }
            }

            SiteLedgerSection(id: "work", title: .localized(.secWork)) {
                SitePageHelpers.ledgerList(workRows)
                HTMLFlow.p(classes: .class(SiteClasses.sectionNote)) {
                    HTMLPhrasing.a(href: isFR ? "/fr/cv" : "/cv") {
                        Text(.actionFullCv)
                        HTMLInteractiveSafe.symbol("arrow.right")
                    }
                }
            }

            SitePageHelpers.ledgerListSection(
                id: "tooling",
                title: .localized(.secTools),
                rows: repoRows(site.swiftToolingRepos)
            )
            SitePageHelpers.ledgerListSection(
                id: "aemi",
                title: .localized(.secPackages),
                rows: repoRows(site.aemiPackagesRepos)
            )
            SitePageHelpers.ledgerListSection(id: "apps", title: .localized(.secApps), rows: appRows)

            SiteLedgerSection(id: "writing", title: .localized(.secWriting)) {
                HTMLFlow.p(classes: .class(SiteClasses.sectionNote)) {
                    HTMLPhrasing.a(href: "/archive") {
                        Text(.actionOlderWriting)
                        HTMLInteractiveSafe.symbol("arrow.right")
                    }
                }
            }

            SitePageHelpers.ledgerListSection(id: "socials", title: .localized(.secSocials), rows: socialRows)
        }
    }

    private func repoRows(_ keys: [String]) -> [LedgerRowItem] {
        keys.compactMap { key -> LedgerRowItem? in
            guard let repo = repos[key] else { return nil }
            return LedgerRowItem(
                href: "https://github.com/\(repo.owner)/\(repo.name)",
                label: repo.name,
                detail: SiteContent.shared.shortDescriptions[key]?.text(locale) ?? repo.description,
                meta: repo.release,
                metaClasses: [SiteClasses.meta, SiteClasses.mono]
            )
        }
    }
}
