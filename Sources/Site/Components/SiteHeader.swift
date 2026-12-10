internal import Esperluette

/// Top site header: H1 `24px` circular portrait + name on Home, B3 chevron back link on subpages
/// (`‹ Back` / `‹ Retour`), and minimal 2-item nav (`Projects · About`).
struct SiteHeader: ScopedView {
    func body(in scope: RenderScope) -> some View {
        let isFR = scope.effectiveLocaleIdentifier.languageCode == "fr"
        let home = isFR ? "/fr/" : "/"
        let projects = isFR ? "/fr/projects" : "/projects"
        let about = isFR ? "/fr/about" : "/about"
        let path = scope.route.path
        let isProjects = path == "/projects" || path == "/fr/projects"
        let isAbout = path == "/about" || path == "/fr/about" || path == "/cv/ats" || path == "/fr/cv/ats"

        return HTMLFlow {
            SiteBrandLink(homePath: home, mode: .chevronBack, backLabel: .localized(.navBack)) {
                PortraitAvatar.header()
                SiteContent.shared.ownerName
            }
            nav(.aria(.label, "Site")) {
                a(href: projects) { Text(.navProjects) }.ariaCurrent(isProjects ? .page : nil)
                a(href: about) { Text(.navAbout) }.ariaCurrent(isAbout ? .page : nil)
            }
        }
    }
}
