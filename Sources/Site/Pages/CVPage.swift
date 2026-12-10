internal import Esperluette

struct CVPage: Page {
    static let routePath = "/about"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]

    var metadata: PageMetadata { SitePageHelpers.aboutMetadata(locale: locale) }

    var body: some View {
        let model = CVViewModel(locale: locale, repos: repos, ats: false)
        let labeledSections: [(id: String, title: String, rows: [CVLabeledRow])] =
            [
                ("skills", model.label(.cvSecSkills), model.skills),
                ("oss", model.label(.cvSecOss), model.openSource)
            ] + model.trailingSections

        SiteShell {
            SiteHeader()
        } content: {
            HTMLFlow.header(classes: .class(CVClasses.cvHead)) {
                div {
                    PortraitAvatar.about(ownerName: model.ownerName)
                    HTMLFlow.h1 { model.ownerName }
                    HTMLFlow.p(classes: .class(CVClasses.cvTitle)) {
                        model.role
                        HTMLPhrasing.span { model.place }
                    }
                }
                .class(PortraitClasses.cvHero)
                HTMLFlow.p { model.summary }
                HTMLFlow.ul(classes: ClassList([.cssClass(CVClasses.cvContact), .cssClass(ThemeClasses.plainList)])) {
                    HTMLListItems.li { HTMLFlow.a(href: "mailto:\(model.email)") { model.email } }
                    HTMLListItems.li { HTMLFlow.a(href: model.phoneTelURL) { model.phone } }
                    HTMLListItems.forEach(model.contactLinks) { link in
                        HTMLListItems.li { HTMLFlow.a(href: link.href) { link.label } }
                    }
                }
                CVDownloadsBar(locale: locale, atsMode: false)
            }

            timelineSection(id: "experience", title: model.label(.cvSecExperience), items: model.experienceEntries)
            timelineSection(id: "education", title: model.label(.cvSecEducation), items: model.educationEntries)

            HTMLFlow.forEach(labeledSections) { section in
                SitePageHelpers.cvLabeledSection(id: section.id, title: section.title, rows: section.rows)
            }

            SiteLedgerSection(id: "interests", title: .localized(.cvSecInterests)) {
                HTMLFlow.p { model.interests }
            }
            SiteFooter(alternatePath: model.isFR ? "/about" : "/fr/about")
        }
    }

    private func timelineSection(id: String, title: String, items: [CVViewModel.CVTimelineItem]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: .verbatim(title)) {
            HTMLFlow.ul(classes: .class(ThemeClasses.plainList)) {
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
