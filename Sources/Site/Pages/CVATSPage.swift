internal import Esperluette

struct CVATSPage: Page {
    static let routePath = "/cv/ats"
    let model: CVViewModel
    let locale: LocaleIdentifier

    var metadata: PageMetadata {
        PageMetadata(
            title: "CV (ATS) · \(model.ownerName)",
            description: model.summary,
            openGraphImage: "https://gcqd.fr/assets/og/cv-ats-\(model.isFR ? "fr" : "en").png",
            jsonLD: [JSONLDEncoder.encode(SiteContent.shared.personEntity(locale: locale))]
        )
    }

    var body: some View {
        SiteShell {
            SiteHeader(alternatePath: model.isFR ? "/cv/ats" : "/fr/cv/ats")
        } content: {
            HTMLFlow.div(classes: .class(ATSClasses.ats)) {
                ATSContactHeader(model: model, locale: locale)

                HTMLFlow.h2 { model.sectionTitle("Summary", fr: "Résumé") }
                HTMLFlow.p { model.summary }

                HTMLFlow.h2 { model.sectionTitle("Experience", fr: "Expérience") }
                SitePageHelpers.atsEntryList(model.experience)

                HTMLFlow.h2 { model.sectionTitle("Education", fr: "Formation") }
                SitePageHelpers.atsEntryList(model.education)

                HTMLFlow.h2 { model.sectionTitle("Skills", fr: "Compétences") }
                atsRowBlock(model.skills)

                HTMLFlow.h2 { "Open source" }
                HTMLFlow.forEach(model.openSource) { row in
                    HTMLFlow.p(classes: .class(ATSClasses.atsKv)) {
                        HTMLPhrasing.strong { row.label }
                        if let rel = row.trailing { " (\(rel))" }
                        if let url = row.url { " — \(row.detail) — \(url)" }
                    }
                }

                HTMLFlow.forEach(model.trailingSections) { group in
                    HTMLFlow.h2 { group.title }
                    atsRowBlock(group.rows)
                }

                HTMLFlow.h2 { model.sectionTitle("Interests", fr: "Centres d’intérêt") }
                HTMLFlow.p { model.interests }
            }
        }
    }

    private func atsRowBlock(_ rows: [CVLabeledRow]) -> HTMLFlow {
        HTMLFlow.forEach(rows) { row in
            let prefix = row.trailing.map { "\(row.label) (\($0)): " } ?? "\(row.label): "
            HTMLFlow.p(classes: .class(ATSClasses.atsKv)) {
                HTMLPhrasing.strong { prefix }
                row.detail
            }
        }
    }
}
