internal import Esperluette

@Page(error: .notFound)
struct NotFoundPage: Page {
    @Environment(\.route) private var route

    private static let routes: [NotFoundRouteItem] = [
        .page(HomePage.self),
        .page(ProjectsPage.self),
        .page(CVPage.self),
        .page(CVATSPage.self, name: "about/ats"),
        .page(ArchivePage.self)
    ]

    var metadata: PageMetadata {
        PageMetadata(
            title: .metaNotFoundTitle(SiteContent.shared.ownerName),
            description: .metaNotFoundDescription,
            scripts: [NotFoundPlayground.script(host: route.siteHost, routes: Self.routes, urlStyle: route.urlStyle)]
        )
    }

    var body: some View {
        SiteShell {
            SiteHeader()
        } content: {
            h1("404")
            p { Text(.notFoundLede) }.class(SiteClasses.lede)
            NotFoundPlayground(host: route.siteHost, routes: Self.routes)
            SiteFooter()
        }
    }
}
