internal import Esperluette
internal import EsperluetteTheme

struct GCQDHomePage: Page {
    static let routePath = "/"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata {
        let lang = locale.languageCode == "fr" ? "fr" : "en"
        return PageMetadata(
            title: GCQDData.ownerName,
            description: locale.languageCode == "fr"
                ? "Ingénieur iOS. Swift, iOS et macOS, outils de développement et design d’interface."
                : "iOS engineer working in Swift across iOS, macOS, developer tools and interface design.",
            openGraphImage: "https://gcqd.fr/assets/og/home-\(lang).png",
            jsonLD: [GCQDData.personJSONLD(locale: locale)]
        )
    }

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let alt = isFR ? "/" : "/fr/"
        let cvPath = isFR ? "/fr/cv" : "/cv"

        PageShell {
            GCQDHeader(alternatePath: alt)
        } content: {
            Heading(1, GCQDData.ownerName, id: "top", classes: [GCQDStyles.visuallyHidden])
            Element("p", classes: [GCQDStyles.lede]) { LocalizedText(.bioMain) }

            Element("section", classes: [GCQDStyles.railWrap]) {
                Element("div", classes: [GCQDStyles.railHead]) {
                    Heading(2, id: "now") { LocalizedText(.secNow) }
                    Link(href: "https://github.com/g-cqd") {
                        LocalizedText(.actionAllGithub)
                        Symbol("arrow.right")
                    }
                }
                ScrollRail(label: isFR ? "En ce moment" : "Working on") {
                    ForEach(GCQDData.nowRepos) { key in
                        if let repo = repos[key] {
                            ProjectCardView(repo: repo, fullKey: key)
                        }
                    }
                }
            }.aria("labelledby", "now")

            LedgerSection(id: "work", title: isFR ? "Parcours" : "Work") {
                Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                    ForEach(GCQDData.workSummary) { item in
                        Element("li", classes: [GCQDStyles.row]) {
                            if let url = item.url?.text(locale) {
                                Link(item.org, href: url)
                            } else {
                                Element("span") { Text(item.org) }
                            }
                            Element("span", classes: [GCQDStyles.rowDesc]) { Text(item.role.text(locale)) }
                            Element("span", classes: [GCQDStyles.rowMeta]) {
                                Text(formatSpan(item.start, item.end, isFR: isFR))
                            }
                        }
                    }
                }
                Element("p", classes: [GCQDStyles.sectionNote]) {
                    Link(href: cvPath) {
                        LocalizedText(.actionFullCv)
                        Symbol("arrow.right")
                    }
                }
            }

            repoLedger(id: "tools", title: isFR ? "Outillage Swift" : "Swift tooling", keys: GCQDData.toolRepos)
            repoLedger(id: "packages", title: isFR ? "Packages Aemi" : "Aemi packages", keys: GCQDData.packageRepos)
            repoLedger(id: "apps", title: isFR ? "Apps & systèmes" : "Apps & systems", keys: GCQDData.appRepos)

            LedgerSection(id: "writing", title: isFR ? "Articles" : "Writing") {
                Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                    ForEach(Array(GCQDData.archivedPosts.prefix(4))) { post in
                        Element("li", classes: [GCQDStyles.row]) {
                            Link(post.title, href: post.routePath)
                            Element("span", classes: [GCQDStyles.rowDesc]) {
                                Element("span", classes: [GCQDStyles.tag]) { LocalizedText(.badgeArchived) }
                            }
                            Element("span", classes: [GCQDStyles.rowMeta]) { Text(String(post.date.prefix(4))) }
                        }
                    }
                }
                Element("p", classes: [GCQDStyles.sectionNote]) {
                    Link(href: "/archive") {
                        LocalizedText(.actionOlderWriting)
                        Symbol("arrow.right")
                    }
                }
            }

            LedgerSection(id: "socials", title: isFR ? "Réseaux" : "Socials") {
                Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                    ForEach(GCQDData.socials) { social in
                        Element("li", classes: [GCQDStyles.row]) {
                            Link(social.name, href: social.url, rel: social.rel)
                            Element("span", classes: [GCQDStyles.rowDesc]) { Text(social.handle) }
                            Element("span")
                        }
                    }
                }
            }
        }
    }

    private func repoLedger(id: String, title: String, keys: [String]) -> some View {
        LedgerSection(id: id, title: title) {
            Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                ForEach(keys) { key in
                    if let repo = repos[key] {
                        Element("li", classes: [GCQDStyles.row]) {
                            Link(repo.name, href: "https://github.com/\(key)")
                            Element("span", classes: [GCQDStyles.rowDesc]) {
                                Text(GCQDData.shortDescriptions[key]?.text(locale) ?? repo.description)
                            }
                            Element("span", classes: [GCQDStyles.rowMeta]) { Text(repo.release ?? "") }
                        }
                    }
                }
            }
        }
    }

    private func formatSpan(_ start: String, _ end: String?, isFR: Bool) -> String {
        guard let end else { return isFR ? "depuis \(start)" : "since \(start)" }
        return start == end ? start : "\(start)–\(end)"
    }
}
