internal import Esperluette

struct SiteHeader: ScopedView {
    let alternatePath: String

    func body(in scope: RenderScope) -> some View {
        let isFR = scope.effectiveLocaleIdentifier.languageCode == "fr"
        let home = isFR ? "/fr/" : "/"
        let projects = isFR ? "/fr/projects" : "/projects"
        let cv = isFR ? "/fr/cv" : "/cv"
        let path = scope.route.path
        let isProjects = path == "/projects" || path == "/fr/projects"
        let isCV = path == "/cv" || path == "/fr/cv" || path == "/cv/ats" || path == "/fr/cv/ats"
        let isArchive = path == "/archive"

        return HTMLFlow {
            a(href: home, classes: .class(ThemeClasses.brand)) { SiteContent.shared.ownerName }
            nav(.aria(.label, "Site")) {
                a(href: projects) { Text(.navProjects) }.ariaCurrent(isProjects ? .page : nil)
                a(href: cv) { Text(.navCv) }.ariaCurrent(isCV ? .page : nil)
                a(href: "/archive") { Text(.navArchive) }.ariaCurrent(isArchive ? .page : nil)
                a(href: alternatePath) { Text(.navLangOther) }
            }
        }
    }
}
