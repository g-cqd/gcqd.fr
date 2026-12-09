internal import Esperluette

struct CVPage: Page {
    static let routePath = "/cv"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata {
        SitePageHelpers.personMetadata(
            title: "CV · \(SiteContent.shared.ownerName)",
            description: CVContent.shared.summary.text(locale),
            ogSlug: "cv",
            locale: locale
        )
    }

    var body: some View {
        let model = CVViewModel(locale: locale, repos: repos, ats: false)
        let labeledSections: [(id: String, title: String, rows: [CVLabeledRow])] =
            [
                ("skills", model.sectionTitle("Skills", fr: "Compétences"), model.skills),
                ("oss", "Open source", model.openSource)
            ] + model.trailingSections

        SiteShell {
            SiteHeader(alternatePath: model.isFR ? "/cv" : "/fr/cv")
        } content: {
            HTMLFlow.header(classes: .class(CVClasses.cvHead)) {
                HTMLFlow.h1 { model.ownerName }
                HTMLFlow.p(classes: .class(CVClasses.cvTitle)) { model.subtitle }
                HTMLFlow.p { model.summary }
                HTMLFlow.ul(classes: .class(CVClasses.cvContact), .role(.list)) {
                    HTMLListItems.li { HTMLFlow.a(href: "mailto:\(model.email)") { model.email } }
                    HTMLListItems.li {
                        ObfuscatedText(model.phone, ariaLabel: model.sectionTitle("Phone", fr: "Téléphone"))
                    }
                    HTMLListItems.forEach(model.contactLinks) { link in
                        HTMLListItems.li { HTMLFlow.a(href: link.href) { link.label } }
                    }
                }
                CVDownloadsBar(locale: locale, atsMode: false)
            }

            timelineSection(
                id: "experience",
                title: model.sectionTitle("Experience", fr: "Expérience"),
                items: model.experienceEntries
            )
            timelineSection(
                id: "education",
                title: model.sectionTitle("Education", fr: "Formation"),
                items: model.educationEntries
            )

            HTMLFlow.forEach(labeledSections) { section in
                SitePageHelpers.cvLabeledSection(id: section.id, title: section.title, rows: section.rows)
            }

            SiteLedgerSection(
                id: "interests",
                title: .verbatim(model.sectionTitle("Interests", fr: "Centres d’intérêt"))
            ) {
                HTMLFlow.p { model.interests }
            }
        }
    }

    private func timelineSection(id: String, title: String, items: [CVViewModel.CVTimelineItem]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: .verbatim(title)) {
            HTMLFlow.ul(.role(.list)) {
                HTMLListItems.forEach(items) { item in
                    SitePageHelpers.cvEntry(
                        org: item.org,
                        url: item.url,
                        span: item.span,
                        roleOrDegree: item.heading,
                        meta: item.meta,
                        focus: item.focus,
                        topics: item.topics,
                        bullets: item.bullets
                    )
                }
            }
        }
    }
}
