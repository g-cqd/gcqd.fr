internal import Esperluette

/// Top site header: H1 `24px` circular portrait + name on Home, B3 chevron back link on subpages
/// (`‹ Back` / `‹ Retour`), and minimal 2-item nav (`Projects · About`).
struct SiteHeader: View {
    @Environment(\.route) private var route

    var body: some View {
        HTMLFlow {
            SiteBrandLink(mode: .chevronBack, backLabel: .localized(.navBack)) {
                PortraitAvatar.header()
                SiteContent.shared.ownerName
            }
            nav {
                a(href: route.href("/projects")) { Text(.navProjects) }
                    .ariaCurrent(route.isActive("/projects") ? .page : nil)
                a(href: route.href("/about")) { Text(.navAbout) }
                    .ariaCurrent(route.isActive(anyOf: "/about", "/cv/ats") ? .page : nil)
            }
            .ariaLabel("Site")
        }
    }
}
