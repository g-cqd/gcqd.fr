internal import Esperluette
internal import Foundation

enum CVExports {
    static func write(to output: String, repos: [String: GitHubRepo]) throws {
        var encoder = AemiJSON.JSONEncoder()
        encoder.options.prettyPrinted = true
        encoder.options.keyOrder = .sorted

        for locale in [LocaleIdentifier.english, LocaleIdentifier.french] {
            let suffix = locale.languageCode == "fr" ? ".fr" : ""
            let txtURL = URL(fileURLWithPath: output).appendingPathComponent("cv\(suffix).txt")
            try renderPlainText(locale: locale, repos: repos).write(to: txtURL, atomically: true, encoding: .utf8)

            let resume = buildJSONResume(locale: locale, repos: repos)
            let bytes = try encoder.encodeToBytes(resume)
            let jsonURL = URL(fileURLWithPath: output).appendingPathComponent("cv\(suffix).json")
            try Data(bytes).write(to: jsonURL, options: .atomic)
        }
    }

    private static func appendSection(_ heading: String, items: [String], to lines: inout [String]) {
        lines.append("")
        lines.append(heading)
        lines.append(contentsOf: items)
    }

    private static func formatBullets<T>(_ items: [T], format: (T) -> String) -> [String] {
        items.map { "- \(format($0))" }
    }

    private static func formatKV(_ items: [CVKeyValue], locale: LocaleIdentifier) -> [String] {
        items.map { "- \($0.key.text(locale)): \($0.value.text(locale))" }
    }

    private static func renderPlainText(locale: LocaleIdentifier, repos: [String: GitHubRepo]) -> String {
        let heading: (LocalizedResource) -> String = { L10n.string($0, locale: locale).uppercased() }
        let site = SiteContent.shared
        let cv = CVContent.shared
        var lines: [String] = [
            site.ownerName,
            cv.title.text(locale),
            cv.location.text(locale),
            "\(site.email) · \(site.phone)",
            "https://gcqd.fr · https://github.com/g-cqd · https://www.linkedin.com/in/gcqd · https://aemi.studio",
            "",
            cv.summary.text(locale)
        ]

        let expLines = cv.experience.flatMap { exp -> [String] in
            let span = CVContent.formatSpan(exp.start, exp.end, locale: locale, ats: true)
            let sub = [exp.kind.text(locale), exp.place?.text(locale)].compactMap(\.self).joined(separator: " · ")
            return ["\(exp.role.text(locale)) — \(exp.org) (\(span))", "  \(sub)"]
                + exp.points.map { "  - \($0.text(locale))" }
        }
        appendSection(heading(.cvSecExperience), items: expLines, to: &lines)

        let eduLines = cv.education.flatMap { edu -> [String] in
            var rows = ["\(edu.degree.text(locale)) — \(edu.org) (\(edu.start) - \(edu.end))"]
            if let place = edu.place { rows.append("  \(place.text(locale))") }
            if let focus = edu.focus { rows.append("  \(focus.text(locale))") }
            rows.append("  \(edu.topics.text(locale))")
            return rows
        }
        appendSection(heading(.cvSecEducation), items: eduLines, to: &lines)
        appendSection(heading(.cvSecSkills), items: formatKV(cv.skills, locale: locale), to: &lines)

        let ossLines: [String] = SiteContent.curatedRepos(from: repos)
            .map { key, repo in
                let desc = site.shortDescriptions[key]?.text(locale) ?? repo.description
                let rel = repo.release.map { " (\($0))" } ?? ""
                return "- \(repo.name)\(rel): \(desc) — https://github.com/\(repo.owner)/\(repo.name)"
            }
        appendSection(heading(.cvSecOss), items: ossLines, to: &lines)

        appendSection(heading(.cvSecAwards), items: formatNamedBullets(cv.awards, locale: locale), to: &lines)
        appendSection(heading(.cvSecInvolvement), items: formatNamedBullets(cv.involvement, locale: locale), to: &lines)
        appendSection(heading(.cvSecLanguages), items: formatKV(cv.languages, locale: locale), to: &lines)
        appendSection(heading(.cvSecInterests), items: [cv.interests.text(locale)], to: &lines)
        return lines.joined(separator: "\n") + "\n"
    }

    private static func formatNamedBullets(_ items: [CVNamedItem], locale: LocaleIdentifier) -> [String] {
        formatBullets(items) {
            "\($0.name) (\($0.formattedWhen(locale: locale, ats: true))): \($0.detail.text(locale))"
        }
    }

    private static func splitCSV(_ text: String) -> [String] {
        text.trimmingCharacters(in: CharacterSet(charactersIn: "."))
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private static func buildJSONResume(locale: LocaleIdentifier, repos: [String: GitHubRepo]) -> JSONResume {
        let site = SiteContent.shared
        let cv = CVContent.shared
        return JSONResume(
            basics: .init(
                name: site.ownerName,
                label: cv.title.text(locale),
                email: site.email,
                phone: site.phone,
                url: "https://gcqd.fr",
                summary: cv.summary.text(locale),
                location: .init(city: L10n.string(.cvLocationCity, locale: locale), countryCode: "DE"),
                profiles: [
                    .init(network: "GitHub", username: "g-cqd", url: "https://github.com/g-cqd"),
                    .init(network: "LinkedIn", username: "gcqd", url: "https://www.linkedin.com/in/gcqd"),
                    .init(network: "Aemi Studio", username: "aemi-studio", url: "https://aemi.studio")
                ]
            ),
            work: cv.experience.map { exp in
                .init(
                    name: exp.org,
                    position: exp.role.text(locale),
                    url: exp.url?.text(locale),
                    startDate: exp.start,
                    endDate: exp.end,
                    summary: exp.kind.text(locale),
                    highlights: exp.points.map { $0.text(locale) }
                )
            },
            education: cv.education.map { edu in
                .init(
                    institution: edu.org,
                    url: edu.url,
                    area: edu.degree.text(locale),
                    startDate: edu.start,
                    endDate: edu.end,
                    courses: splitCSV(edu.topics.text(locale))
                )
            },
            skills: cv.skills.map { .init(name: $0.key.text(locale), keywords: splitCSV($0.value.text(locale))) },
            projects: SiteContent.curatedRepos(from: repos)
                .map { key, repo in
                    .init(
                        name: repo.name,
                        description: site.shortDescriptions[key]?.text(locale) ?? repo.description,
                        url: "https://github.com/\(repo.owner)/\(repo.name)",
                        version: repo.release
                    )
                },
            awards: cv.awards.map {
                .init(
                    title: $0.name,
                    date: $0.formattedWhen(locale: locale, ats: true),
                    summary: $0.detail.text(locale)
                )
            },
            volunteer: cv.involvement.map {
                .init(
                    organization: $0.name,
                    position: $0.detail.text(locale),
                    url: $0.url,
                    summary: $0.formattedWhen(locale: locale, ats: true)
                )
            },
            languages: cv.languages.map { .init(language: $0.key.text(locale), fluency: $0.value.text(locale)) },
            interests: [
                .init(
                    name: L10n.string(.cvSecInterests, locale: locale),
                    keywords: splitCSV(cv.interests.text(locale))
                )
            ]
        )
    }
}

private struct JSONResume: Encodable {
    struct Basics: Encodable {
        let name, label, email, phone, url, summary: String
        let location: Location
        let profiles: [Profile]
    }
    struct Location: Encodable { let city, countryCode: String }
    struct Profile: Encodable { let network, username, url: String }
    struct Work: Encodable {
        let name, position: String
        let url: String?
        let startDate: String
        let endDate: String?
        let summary: String
        let highlights: [String]
    }
    struct Education: Encodable {
        let institution: String
        let url: String?
        let area, startDate, endDate: String
        let courses: [String]
    }
    struct Skill: Encodable {
        let name: String
        let keywords: [String]
    }
    struct Project: Encodable {
        let name, description, url: String
        let version: String?
    }
    struct Award: Encodable { let title, date, summary: String }
    struct Volunteer: Encodable {
        let organization, position: String
        let url: String?
        let summary: String
    }
    struct Language: Encodable { let language, fluency: String }
    struct Interest: Encodable {
        let name: String
        let keywords: [String]
    }

    let basics: Basics
    let work: [Work]
    let education: [Education]
    let skills: [Skill]
    let projects: [Project]
    let awards: [Award]
    let volunteer: [Volunteer]
    let languages: [Language]
    let interests: [Interest]
}
