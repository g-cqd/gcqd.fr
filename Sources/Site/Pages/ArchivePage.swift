internal import Esperluette

struct ArchivePage: Page {
    static let routePath = "/archive"

    var metadata: PageMetadata {
        PageMetadata(
            title: "Archive · \(SiteContent.shared.ownerName)",
            description: "Archived articles and earlier projects.",
            openGraphImage: "https://gcqd.fr/assets/og/archive.png"
        )
    }

    var body: some View {
        let site = SiteContent.shared
        let byYear = Dictionary(grouping: site.archivedPosts) { String($0.date.prefix(4)) }
        let years = ["2024", "2022", "2021", "2019", "2018"]
        let artifactRows = site.artifacts.map {
            LedgerRowItem(href: $0.url, label: $0.name, meta: DateDuration.resolveOngoingRange($0.years))
        }

        SiteShell {
            SiteHeader()
        } content: {
            HTMLFlow.h1(classes: .class(SiteClasses.visuallyHidden)) { "Archive" }
            HTMLFlow.p(classes: .class(SiteClasses.lede)) { Text(.archiveIntro) }
            HTMLFlow.forEach(years) { year in
                if let list = byYear[year], !list.isEmpty {
                    let rows = list.map { post in
                        LedgerRowItem(
                            href: post.routePath,
                            label: post.title,
                            meta: post.locale == "fr" ? "FR" : post.date,
                            metaClasses: .class(post.locale == "fr" ? SiteClasses.tag : SiteClasses.meta)
                        )
                    }
                    SitePageHelpers.ledgerListSection(id: "y\(year)", title: .verbatim(year), rows: rows)
                }
            }
            SitePageHelpers.ledgerListSection(id: "artifacts", title: "Artifacts", rows: artifactRows)
            SiteFooter(alternatePath: "/fr/")
        }
    }
}
