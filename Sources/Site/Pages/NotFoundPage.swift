internal import Esperluette

@Page(error: .notFound)
struct NotFoundPage: Page {
    let metadata = PageMetadata(
        title: "404 · \(SiteContent.shared.ownerName)",
        description: "Page not found."
    )

    var body: some View {
        SiteShell {
            SiteHeader()
        } content: {
            h1("404")
            p("This page could not be found.").class(SiteClasses.lede)
            SiteFooter()
        }
    }
}
