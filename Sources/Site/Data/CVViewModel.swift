internal import Esperluette

struct CVViewModel: Sendable {
    let locale: LocaleIdentifier
    let isFR: Bool
    let ownerName: String
    let role: String
    let place: String
    var subtitle: String { "\(role) · \(place)" }
    let summary: String
    let email: String
    let phone: String
    let interests: String
    let experience: [ATSEntryItem]
    let education: [ATSEntryItem]
    let experienceEntries: [CVTimelineItem]
    let educationEntries: [CVTimelineItem]
    let skills: [CVLabeledRow]
    let openSource: [CVLabeledRow]
    let awards: [CVLabeledRow]
    let involvement: [CVLabeledRow]
    let languages: [CVLabeledRow]

    struct CVTimelineItem: Sendable {
        let org: String
        let url: String?
        let span: String
        let heading: String
        let meta: String?
        let focus: String?
        let topics: String?
        let bullets: [String]
    }

    init(locale: LocaleIdentifier, repos: [String: GitHubRepo], ats: Bool) {
        let site = SiteContent.shared
        let cv = CVContent.shared
        self.locale = locale
        isFR = locale.languageCode == "fr"
        ownerName = site.ownerName
        role = cv.title.text(locale)
        place = cv.location.text(locale)
        summary = cv.summary.text(locale)
        email = site.email
        phone = site.phone
        interests = cv.interests.text(locale)

        experienceEntries = cv.experience.map { exp in
            CVTimelineItem(
                org: exp.org,
                url: exp.url?.text(locale),
                span: CVContent.formatSpan(exp.start, exp.end, locale: locale, ats: ats),
                heading: exp.role.text(locale),
                meta: [exp.kind.text(locale), exp.place?.text(locale)].compactMap(\.self)
                    .joined(separator: Typography.separator(ats: ats)),
                focus: nil,
                topics: nil,
                bullets: exp.points.map { $0.text(locale) }
            )
        }
        educationEntries = cv.education.map { edu in
            CVTimelineItem(
                org: edu.org,
                url: edu.url,
                span: CVContent.formatSpan(edu.start, edu.end, locale: locale, ats: ats),
                heading: edu.degree.text(locale),
                meta: edu.place?.text(locale),
                focus: edu.focus?.text(locale),
                topics: edu.topics.text(locale),
                bullets: []
            )
        }
        experience = experienceEntries.map {
            ATSEntryItem(
                heading: "\($0.heading), \($0.org)",
                span: $0.span,
                meta: $0.meta,
                summary: nil,
                topics: nil,
                bullets: $0.bullets
            )
        }
        education = educationEntries.map {
            ATSEntryItem(
                heading: "\($0.heading), \($0.org)",
                span: $0.span,
                meta: $0.meta,
                summary: $0.focus,
                topics: $0.topics,
                bullets: []
            )
        }
        skills = cv.skills.map { CVLabeledRow(label: $0.key.text(locale), detail: $0.value.text(locale)) }
        openSource = site.cvProjects.compactMap { key in
            guard let repo = repos[key] else { return nil }
            return CVLabeledRow(
                label: repo.name,
                url: "https://github.com/\(repo.owner)/\(repo.name)",
                detail: site.shortDescriptions[key]?.text(locale) ?? repo.description,
                trailing: repo.release,
                trailingClasses: [CVClasses.when, SiteClasses.mono]
            )
        }
        awards = cv.awards.map {
            CVLabeledRow(label: $0.name, url: $0.url, detail: $0.detail.text(locale), trailing: $0.when.text(locale))
        }
        involvement = cv.involvement.map {
            CVLabeledRow(label: $0.name, url: $0.url, detail: $0.detail.text(locale), trailing: $0.when.text(locale))
        }
        languages = cv.languages.map { CVLabeledRow(label: $0.key.text(locale), detail: $0.value.text(locale)) }
    }

    func label(_ resource: LocalizedResource) -> String { L10n.string(resource, locale: locale) }

    var phoneTelURL: String {
        "tel:" + phone.filter { $0 == "+" || $0.isASCII && $0.isNumber }
    }

    var contactLinks: [(label: String, href: String)] {
        [
            ("gcqd.fr", "https://gcqd.fr"),
            ("github.com/g-cqd", "https://github.com/g-cqd"),
            ("linkedin.com/in/gcqd", "https://www.linkedin.com/in/gcqd"),
            ("aemi.studio", "https://aemi.studio")
        ]
    }

    var trailingSections: [(id: String, title: String, rows: [CVLabeledRow])] {
        [
            ("awards", label(.cvSecAwards), awards),
            ("involvement", label(.cvSecInvolvement), involvement),
            ("languages", label(.cvSecLanguages), languages)
        ]
    }
}
