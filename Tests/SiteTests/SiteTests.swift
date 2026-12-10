import AemiCSS
import AemiCSSLinter
import Esperluette
import Foundation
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

    @Test("Curated repos rank by recency × stars × recent activity and cap at 8")
    func curatedReposRanking() {
        let sample: [String: GitHubRepo] = [
            "g-cqd/gcqd.fr": GitHubRepo(
                owner: "g-cqd",
                name: "gcqd.fr",
                description: "Personal website",
                release: nil,
                pushed: "2026-12-09T12:00:00Z",
                stars: 50,
                weekly: [100],
                languages: ["Swift": 100]
            ),
            "g-cqd/StarredActive": GitHubRepo(
                owner: "g-cqd",
                name: "StarredActive",
                description: "Starred and active",
                release: nil,
                pushed: "2026-12-09T10:00:00Z",
                stars: 28,
                weekly: [40, 50],
                languages: ["Swift": 100]
            ),
            "g-cqd/HighMomentum": GitHubRepo(
                owner: "g-cqd",
                name: "HighMomentum",
                description: "Very high recent commit activity",
                release: nil,
                pushed: "2026-12-09T12:00:00Z",
                stars: 1,
                weekly: [800, 600],
                languages: ["Swift": 100]
            ),
            "g-cqd/Stale": GitHubRepo(
                owner: "g-cqd",
                name: "Stale",
                description: "Old repo",
                release: nil,
                pushed: "2024-01-01T00:00:00Z",
                stars: 5,
                weekly: [10],
                languages: ["Swift": 100]
            )
        ]
        let ranked = SiteContent.curatedRepos(from: sample, limit: 8)
        #expect(ranked.map(\.repo.name) == ["StarredActive", "HighMomentum", "Stale"])
    }

    @Test("DateDuration rounds >=1yr to integer years, keeps <1yr as months, and formats locale dates")
    func ongoingDateDurations() throws {
        var comps = DateComponents()
        comps.calendar = Calendar(identifier: .gregorian)
        comps.timeZone = TimeZone(secondsFromGMT: 0)
        comps.year = 2026
        comps.month = 12
        comps.day = 10
        let ref = try #require(comps.date)

        #expect(DateDuration.elapsed(since: "2025-01", locale: .english, now: ref) == "2 yrs")
        #expect(DateDuration.elapsed(since: "2025-01", locale: .french, now: ref) == "2 ans")
        #expect(DateDuration.elapsed(since: "2026-06", locale: .english, now: ref) == "6 mos")
        #expect(DateDuration.elapsed(since: "2026-06", locale: .french, now: ref) == "6 mois")
        #expect(DateDuration.formatSince("2019", locale: .english, ats: true, now: ref) == "Since 2019 (7 yrs)")
        #expect(DateDuration.formatSince("2019", locale: .french, ats: true, now: ref) == "Depuis 2019 (7 ans)")
        #expect(DateDuration.formatYearMonth("2025-01", locale: .english) == "Jan 2025")
        #expect(DateDuration.formatYearMonth("2025-01", locale: .french) == "janv. 2025")
        #expect(DateDuration.resolveOngoingRange("2022–", now: ref) == "2022–2026")
    }
}
