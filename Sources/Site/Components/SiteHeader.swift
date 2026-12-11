internal import Esperluette

/// Top site header: H1 `24px` circular portrait + name on Home, B3 chevron back link on subpages
/// (`‹ Back` / `‹ Retour`), and minimal 2-item nav (`Projects · About`).
struct SiteHeader: View {
    var body: some View {
        HTMLFlow {
            SiteBrandLink(mode: .chevronBack, backLabel: .localized(.navBack)) {
                PortraitAvatar.header()
                SiteContent.shared.ownerName
            }
            nav {
                SiteNavLink(to: ProjectsPage.self) { Text(.navProjects) }
                SiteNavLink(to: CVPage.self) { Text(.navAbout) }
            }
            .ariaLabel(.localized(.a11ySiteNavigation))
        }
    }
}
