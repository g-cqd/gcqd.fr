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
                meta: Self.formatHomeSpan(item.start, item.end, isFR: isFR)
            )
        }
        let socialRows = site.socials.map {
            LedgerRowItem(href: $0.url, label: $0.name, detail: $0.handle, meta: "", relMe: $0.isMe)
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
                        HTMLInteractiveSafe.symbol("arrow.right")
                    }
                }
                SiteScrollRail(label: isFR ? "En ce moment" : "Working on") {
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
                id: "tools",
                title: .localized(.secTools),
                rows: repoRows(site.swiftToolingRepos)
            )
            SitePageHelpers.ledgerListSection(
                id: "packages",
                title: .localized(.secPackages),
                rows: repoRows(site.aemiPackagesRepos)
            )
            SitePageHelpers.ledgerListSection(
                id: "apps",
                title: .localized(.secApps),
                rows: repoRows(site.appRepos)
            )

            SiteLedgerSection(id: "writing", title: .localized(.secWriting)) {
                HTMLFlow.ul(classes: .class(SiteClasses.rows), .role(.list)) {
                    HTMLListItems.forEach(Array(site.archivedPosts.prefix(4))) { post in
                        HTMLListItems.li(classes: .class(SiteClasses.row)) {
                            HTMLFlow.a(href: post.routePath) { post.title }
                            HTMLFlow.span(classes: .class(SiteClasses.desc)) {
                                HTMLPhrasing.span(classes: .class(SiteClasses.tag)) { Text(.badgeArchived) }
                            }
                            HTMLFlow.span(classes: .class(SiteClasses.meta)) { String(post.date.prefix(4)) }
                        }
                    }
                }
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
                meta: repo.release ?? ""
            )
        }
    }

    private static func formatHomeSpan(_ start: String, _ end: String?, isFR: Bool) -> String {
        guard let end else { return isFR ? "depuis \(start)" : "since \(start)" }
        return start == end ? start : "\(start)–\(end)"
    }
}
