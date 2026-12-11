internal import Esperluette

@Page("/about", section: .custom("cv"), aliases: ["/cv"])
struct CVPage: Page {
    @Environment(\.localeIdentifier) private var locale
    @Store(GitHubReposStore.self) private var repos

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
            header {
                div {
                    PortraitAvatar.about(ownerName: model.ownerName)
                    h1 { model.ownerName }
                    p {
                        model.role
                        span(model.place)
                    }
                    .class(CVClasses.cvTitle)
                }
                .class(PortraitClasses.cvHero)
                p { model.summary }
                ul {
                    li { a(model.email, href: "mailto:\(model.email)") }
                    li { a(model.phone, href: model.phoneTelURL) }
                    for link in model.contactLinks {
                        li { a(link.label, href: link.href) }
                    }
                }
                .class(CVClasses.cvContact, ThemeClasses.plainList)
                CVDownloadsBar(atsMode: false)
            }
            .class(CVClasses.cvHead)

            timelineSection(id: "experience", title: model.label(.cvSecExperience), items: model.experienceEntries)
            timelineSection(id: "education", title: model.label(.cvSecEducation), items: model.educationEntries)

            for section in labeledSections {
                SitePageHelpers.cvLabeledSection(id: section.id, title: section.title, rows: section.rows)
            }

            SiteLedgerSection(id: "interests", title: .localized(.cvSecInterests)) {
                p { model.interests }
            }
            SiteFooter()
        }
    }

    private func timelineSection(id: String, title: String, items: [CVViewModel.CVTimelineItem]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: .verbatim(title)) {
            ul {
                for item in items {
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
            .class(ThemeClasses.plainList)
        }
    }
}
