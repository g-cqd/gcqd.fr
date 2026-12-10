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
            HTMLFlow.h1 { "404" }
            HTMLFlow.p(classes: .class(SiteClasses.lede)) { "This page could not be found." }
            HTMLFlow.p(classes: .class(SiteClasses.sectionNote)) {
                HTMLPhrasing.a(href: "/") {
                    "Back to home"
                    HTMLInteractiveSafe.symbol("arrow.right")
                }
            }
            SiteFooter(alternatePath: "/fr/")
        }
    }
}
