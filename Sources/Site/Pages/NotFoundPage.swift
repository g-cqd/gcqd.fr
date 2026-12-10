internal import Esperluette

@Page("/404.html", localized: false, section: "error")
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
            SiteFooter(alternatePath: "/fr/")
        }
    }
}
