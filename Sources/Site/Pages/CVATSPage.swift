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
            SiteHeader()
        } content: {
            div {
                ATSContactHeader(model: model)

                h2 { Text(.cvSecSummary) }
                p { model.summary }

                h2 { Text(.cvSecExperience) }
                SitePageHelpers.atsEntryList(model.experience)

                h2 { Text(.cvSecEducation) }
                SitePageHelpers.atsEntryList(model.education)

                h2 { Text(.cvSecSkills) }
                atsRowBlock(model.skills)

                h2 { Text(.cvSecOss) }
                for row in model.openSource {
                    p {
                        strong { row.label }
                        if let rel = row.trailing { " (\(rel))" }
                        if let url = row.url { " — \(row.detail) — \(url)" }
                    }
                    .class(ATSClasses.atsKv)
                }

                for group in model.trailingSections {
                    h2 { group.title }
                    atsRowBlock(group.rows)
                }

                h2 { Text(.cvSecInterests) }
                p { model.interests }
            }
            .class(ATSClasses.ats)
        }
    }

    private func atsRowBlock(_ rows: [CVLabeledRow]) -> HTMLFlow {
        HTMLFlow {
            for row in rows {
                let prefix = row.trailing.map { "\(row.label) (\($0)): " } ?? "\(row.label): "
                p {
                    strong { prefix }
                    row.detail
                }
                .class(ATSClasses.atsKv)
            }
        }
    }
}
