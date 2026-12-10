internal import Esperluette

struct NotFoundPage: Page {
    static let routePath = "/404.html"

    var metadata: PageMetadata {
        PageMetadata(title: "404 · \(SiteContent.shared.ownerName)", description: "Page not found.")
    }

    var body: some View {
        SiteShell {
            SiteHeader()
        } content: {
            h1("404")
            p("This page could not be found.").class(SiteClasses.lede)
            p {
                a(href: "/") {
                    "Back to home"
                    symbol("arrow.right")
                }
            }
            .class(SiteClasses.sectionNote)
            SiteFooter(alternatePath: "/fr/")
        }
    }
}
