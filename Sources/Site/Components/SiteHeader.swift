internal import Esperluette

/// Top site header: B3 chevron back link on subpages (`‹ Back` / `‹ Retour`), brand on home,
/// and minimal 2-item nav (`Projects · About`) with Archive and language switcher in `SiteFooter`.
struct SiteHeader: ScopedView {
    func body(in scope: RenderScope) -> some View {
        let isFR = scope.effectiveLocaleIdentifier.languageCode == "fr"
        let home = isFR ? "/fr/" : "/"
        let projects = isFR ? "/fr/projects" : "/projects"
        let about = isFR ? "/fr/cv" : "/cv"
        let path = scope.route.path
        let isProjects = path == "/projects" || path == "/fr/projects"
        let isAbout = path == "/cv" || path == "/fr/cv" || path == "/cv/ats" || path == "/fr/cv/ats"

        return HTMLFlow {
            SiteBrandLink(homePath: home, mode: .chevronBack) { SiteContent.shared.ownerName }
            nav(.aria(.label, "Site")) {
                a(href: projects) { Text(.navProjects) }.ariaCurrent(isProjects ? .page : nil)
                a(href: about) { Text(.navAbout) }.ariaCurrent(isAbout ? .page : nil)
            }
        }
    }
}
