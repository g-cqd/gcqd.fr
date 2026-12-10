internal import Esperluette

struct HomePage: Page {
    static let routePath = "/"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]
    let publicRepoCount: Int

    var metadata: PageMetadata {
        let base = SitePageHelpers.personMetadata(
            title: SiteContent.shared.ownerName,
            description: L10n.string(.metaHomeDescription, locale: locale),
            ogSlug: "home",
            locale: locale
        )
        var ld = base.jsonLD
        if let catalogLD = ProjectCatalogExports.catalogJSONLD(repos: repos) {
            ld.append(catalogLD)
        }
        return PageMetadata(
            title: base.title,
            description: base.description,
            openGraphImage: base.openGraphImage,
            jsonLD: ld
        )
    }

    private struct LayoutModeOption {
        let id: String
        let symbol: String
        let label: LocalizedResource
        let isDefault: Bool
    }

    private static let layoutModes: [LayoutModeOption] = [
        LayoutModeOption(id: "now-rail", symbol: "rectangle", label: .layoutCarousel, isDefault: true),
        LayoutModeOption(id: "now-grid", symbol: "rectangle.grid.2x2", label: .layoutGrid, isDefault: false),
        LayoutModeOption(id: "now-list", symbol: "rectangle.grid.1x3", label: .layoutList, isDefault: false)
    ]

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let site = SiteContent.shared
        let workRows = site.work.map { item in
            LedgerRowItem(
                href: item.url.text(locale),
                label: item.org,
                detail: item.role.text(locale),
                meta: Self.formatHomeSpan(item.start, item.end, locale: locale)
            )
        }
        let socialRows = site.socials.map {
            LedgerRowItem(href: $0.url, label: $0.name, detail: $0.handle, meta: nil, relMe: $0.isMe)
        }

        SiteShell {
            SiteHeader(alternatePath: isFR ? "/" : "/fr/")
        } content: {
            HTMLFlow.h1(classes: .class(SiteClasses.visuallyHidden)) { site.ownerName }
            HTMLFlow.p(classes: .class(SiteClasses.lede)) { Text(.bioMain) }

            HTMLFlow.section(classes: .class(SiteClasses.railWrap), .aria(.labelledby, "now")) {
                HTMLFlow.forEach(Self.layoutModes) { mode in
                    if mode.isDefault {
                        HTMLFlow.input(
                            .type("radio"),
                            .custom("name", "now-layout"),
                            .id(mode.id),
                            .custom("checked"),
                            .data("markdown", "skip")
                        )
                    } else {
                        HTMLFlow.input(
                            .type("radio"),
                            .custom("name", "now-layout"),
                            .id(mode.id),
                            .data("markdown", "skip")
                        )
                    }
                }
                HTMLFlow.div(classes: .class(SiteClasses.railHead)) {
                    HTMLFlow.h2(id: "now") { Text(.secNow) }
                    HTMLFlow.div(
                        classes: .class(SiteClasses.layoutSwitch),
                        .custom("role", "group"),
                        .aria(.label, .localized(.layoutSwitcher)),
                        .data("markdown", "skip")
                    ) {
                        HTMLFlow.forEach(Self.layoutModes) { mode in
                            HTMLFlow.label(.for(mode.id), .title(.localized(mode.label))) {
                                HTMLInteractiveSafe.symbol(mode.symbol)
                                HTMLInteractiveSafe.span(classes: .class(SiteClasses.visuallyHidden)) {
                                    Text(mode.label)
                                }
                            }
                        }
                    }
                }
                let featured = SiteContent.curatedRepos(from: repos)
                let remainingRepos = Int64(max(0, publicRepoCount - featured.count))
                SiteScrollRail(label: .localized(.secNow)) {
                    HTMLListItems.forEach(featured) { entry in
                        HTMLListItems.li { ProjectCard(repo: entry.repo) }
                    }
                    if remainingRepos > 0 {
                        let cardSubtitle = L10n.string(.githubOtherRepos(remainingRepos), locale: locale)
                        HTMLListItems.li(classes: .class(CardLayoutClasses.cardMoreItem)) {
                            HTMLFlow.a(
                                href: "https://github.com/g-cqd",
                                classes: ClassList([
                                    .cssClass(SiteClasses.card),
                                    .cssClass(CardLayoutClasses.cardGhost)
                                ]),
                                .aria(.label, .verbatim("GitHub — \(cardSubtitle)"))
                            ) {
                                HTMLInteractiveSafe.span(classes: .class(CardLayoutClasses.ghostCardBody)) {
                                    HTMLInteractiveSafe.span(classes: .class(SiteClasses.repo)) {
                                        "GitHub"
                                        HTMLInteractiveSafe.symbol("arrow.up.right")
                                    }
                                    HTMLInteractiveSafe.span(classes: .class(SiteClasses.about)) {
                                        Text(.githubOtherRepos(remainingRepos))
                                    }
                                }
                                HTMLInteractiveSafe.span(
                                    classes: .class(CardLayoutClasses.ghostListLabel),
                                    .ariaHidden(),
                                    .data("markdown", "skip")
                                ) {
                                    Text(.githubMoreList(remainingRepos))
                                    HTMLInteractiveSafe.symbol("arrow.up.right")
                                }
                            }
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

            SiteLedgerSection(id: "writing", title: .localized(.secWriting)) {
                HTMLFlow.ul(classes: .class(SiteClasses.rows), .role(.list)) {
                    HTMLListItems.forEach(Array(site.archivedPosts.prefix(4))) { post in
                        HTMLListItems.li(
                            classes: ClassList([.cssClass(SiteClasses.row), .cssClass(CardLayoutClasses.rowTagged)])
                        ) {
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

    private static func formatHomeSpan(_ start: String, _ end: String?, locale: LocaleIdentifier) -> String {
        guard let end else { return L10n.string(.dateSince(start), locale: locale) }
        return start == end ? start : "\(start)–\(end)"
    }
}
