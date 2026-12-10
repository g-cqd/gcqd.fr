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
                    div {
                        HTMLFlow.h1 { model.ownerName }
                        HTMLFlow.p(classes: .class(CVClasses.cvTitle)) {
                            model.role
                            HTMLPhrasing.span { model.place }
                        }
                    }
                }
                .class(PortraitClasses.cvHero)
                HTMLFlow.p { model.summary }
                HTMLFlow.ul(classes: .class(CVClasses.cvContact), .role(.list)) {
                    HTMLListItems.li { HTMLFlow.a(href: "mailto:\(model.email)") { model.email } }
                    HTMLListItems.li {
                        ObfuscatedText(
                            model.phone,
                            ariaLabel: model.label(.cvContactPhone),
                            href: model.phoneTelURL
                        )
                    }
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
