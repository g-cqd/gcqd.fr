import AemiCSS
import AemiCSSLinter
import Esperluette
import Testing

@testable import Site

@Suite("gcqd.fr Site Verification")
struct SiteTests {
    @Test("Site stylesheet passes AemiCSSLinter and W3CCSSValidator")
    func stylesheetValidates() {
        let flat = SiteTheme.styleSheet.flattened()
        let lintErrors = AemiCSSLinter.lint(flat).filter { $0.severity == .error }
        #expect(lintErrors.isEmpty, "Linter errors: \(lintErrors)")
        let css = CSSSerializer.serialize(flat)
        let w3cErrors = W3CCSSValidator.validate(css)
        #expect(w3cErrors.isEmpty, "W3C CSS errors: \(w3cErrors)")
    }

    @Test("Site and CV JSON resources decode cleanly")
    func resourcesDecode() {
        let site = SiteContent.shared
        let cv = CVContent.shared
        #expect(!site.ownerName.isEmpty)
        #expect(site.archivedPosts.count == 13)
        #expect(!cv.experience.isEmpty)
        #expect(!cv.education.isEmpty)
    }
}
