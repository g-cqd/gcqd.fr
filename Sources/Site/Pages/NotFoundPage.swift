internal import Esperluette

@Page(error: .notFound)
struct NotFoundPage: Page {
    private static let routes: [NotFoundRouteItem] = [
        .page(HomePage.self),
        .page(ProjectsPage.self),
        .page(CVPage.self),
        .page(CVATSPage.self, name: "about/ats"),
        .page(ArchivePage.self)
    ]

    let metadata = PageMetadata(
        title: "404 · \(SiteContent.shared.ownerName)",
        description: "Page not found.",
        scripts: [NotFoundPlayground.script(host: "gcqd.fr", routes: NotFoundPage.routes)]
    )

    var body: some View {
        SiteShell {
            SiteHeader()
        } content: {
            h1("404")
            p("This page could not be found.").class(SiteClasses.lede)
            NotFoundPlayground(host: "gcqd.fr", routes: Self.routes)
            SiteFooter()
        }
    }
}
