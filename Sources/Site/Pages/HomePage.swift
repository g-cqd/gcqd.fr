internal import Esperluette

@Page("/")
struct HomePage: Page {
    @Environment(\.localeIdentifier) private var locale
    @Store(GitHubReposStore.self) private var repos
    @Store(GitHubProfileStore.self) private var profile

    private var publicRepoCount: Int { profile?.publicRepos ?? repos.count }

    var metadata: PageMetadata {
        SitePageHelpers.personWithCatalogMetadata(
            title: SiteContent.shared.ownerName,
            description: L10n.string(.metaHomeDescription, locale: locale),
            ogSlug: "home",
            locale: locale,
            repos: repos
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
            SiteHeader()
        } content: {
            h1 { site.ownerName }.class(SiteClasses.visuallyHidden)
            p { Text(.bioMain) }.class(SiteClasses.lede)

            section {
                SitePageHelpers.radioInputs(
                    name: "now-layout",
                    ids: Self.layoutModes.map(\.id),
                    defaultID: "now-rail"
                )
                div {
                    h2(id: "now") { Text(.secNow) }
                    div(.custom("role", "group")) {
                        for mode in Self.layoutModes {
                            label(for: mode.id, .title(.localized(mode.label))) {
                                symbol(mode.symbol)
                                span { Text(mode.label) }.class(SiteClasses.visuallyHidden)
                            }
                        }
                    }
                    .class(SiteClasses.layoutSwitch)
                    .ariaLabel(.localized(.layoutSwitcher))
                    .markdownSkip()
                }
                .class(SiteClasses.railHead)
                let featured = SiteContent.curatedRepos(from: repos)
                let remainingRepos = Int64(max(0, publicRepoCount - featured.count))
                SiteScrollRail(label: .localized(.secNow)) {
                    for entry in featured {
                        li { ProjectCard(repo: entry.repo) }
                    }
                    if remainingRepos > 0 {
                        li {
                            a(href: "https://github.com/g-cqd") {
                                span {
                                    span {
                                        "GitHub"
                                        symbol("arrow.up.right")
                                    }
                                    .class(SiteClasses.repo)
                                    span { Text(.githubOtherRepos(remainingRepos)) }.class(SiteClasses.about)
                                }
                                .class(CardLayoutClasses.ghostCardBody)
                                span {
                                    Text(.githubMoreList)
                                    symbol("arrow.up.right")
                                }
                                .class(CardLayoutClasses.ghostListLabel)
                                .markdownSkip()
                            }
                            .class(SiteClasses.card, CardLayoutClasses.cardGhost)
                        }
                        .class(CardLayoutClasses.cardMoreItem)
                    }
                }
            }
            .class(SiteClasses.railWrap)
            .ariaLabelledBy("now")

            SiteLedgerSection(id: "work", title: .localized(.secWork)) {
                SitePageHelpers.ledgerList(workRows)
                p {
                    SiteLink(to: CVPage.self, ariaLabel: .localized(.actionFullCvAria)) {
                        Text(.actionFullCv)
                        symbol("arrow.right")
                    }
                }
                .class(SiteClasses.sectionNote)
            }

            SiteLedgerSection(id: "writing", title: .localized(.secWriting)) {
                ul {
                    for post in Array(site.archivedPosts.prefix(4)) {
                        li {
                            SiteLink(to: post) { post.title }
                            span {
                                span { Text(.badgeArchived) }.class(SiteClasses.tag)
                            }
                            .class(SiteClasses.desc)
                            span(String(post.date.prefix(4))).class(SiteClasses.meta)
                        }
                        .class(SiteClasses.row, CardLayoutClasses.rowTagged)
                    }
                }
                .class(SiteClasses.rows, ThemeClasses.plainList)
                p {
                    SiteLink(
                        to: ArchivePage.self,
                        ariaLabel: .localized(.actionOlderWritingAria(Int64(site.archivedPosts.count)))
                    ) {
                        Text(.actionOlderWriting)
                        symbol("arrow.right")
                    }
                }
                .class(SiteClasses.sectionNote)
            }

            SitePageHelpers.ledgerListSection(id: "socials", title: .localized(.secSocials), rows: socialRows)
            SiteFooter()
        }
    }

    private static func formatHomeSpan(_ start: String, _ end: String?, locale: LocaleIdentifier) -> String {
        guard let end else { return L10n.string(.dateSince(start), locale: locale) }
        return start == end ? start : "\(start)–\(end)"
    }
}
