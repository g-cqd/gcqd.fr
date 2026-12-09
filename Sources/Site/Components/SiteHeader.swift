internal import Esperluette

struct SiteHeader: ScopedView {
    let alternatePath: String

    func body(in scope: RenderScope) -> some View {
        let isFR = scope.effectiveLocaleIdentifier.languageCode == "fr"
        let home = isFR ? "/fr/" : "/"
        let cv = isFR ? "/fr/cv" : "/cv"
        let path = scope.route.path
        let isCV = path == "/cv" || path == "/fr/cv" || path == "/cv/ats" || path == "/fr/cv/ats"
        let isArchive = path == "/archive"

        return HTMLFlow {
            HTMLFlow.a(href: home, classes: .class(ThemeClasses.brand)) { SiteContent.shared.ownerName }
            HTMLFlow.nav(.aria(.label, "Site")) {
                HTMLFlow.a(href: cv) { Text(.navCv) }.ariaCurrent(isCV ? .page : nil)
                HTMLFlow.a(href: "/archive") { Text(.navArchive) }.ariaCurrent(isArchive ? .page : nil)
                HTMLFlow.a(href: alternatePath) { Text(.navLangOther) }
            }
        }
    }
}
