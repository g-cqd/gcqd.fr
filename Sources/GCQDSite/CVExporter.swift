internal import Esperluette
internal import Foundation

enum CVExporter {
    static func writeExports(to output: String, repos: [String: GitHubRepo]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]

        for locale in [LocaleIdentifier.english, LocaleIdentifier.french] {
            let suffix = locale.languageCode == "fr" ? ".fr" : ""
            let txtURL = URL(fileURLWithPath: output).appendingPathComponent("cv\(suffix).txt")
            try renderPlainText(locale: locale, repos: repos).write(to: txtURL, atomically: true, encoding: .utf8)

            let resume = buildJSONResume(locale: locale, repos: repos)
            let data = try encoder.encode(resume)
            let jsonURL = URL(fileURLWithPath: output).appendingPathComponent("cv\(suffix).json")
            try data.write(to: jsonURL, options: .atomic)
        }
    }

    private static func renderPlainText(locale: LocaleIdentifier, repos: [String: GitHubRepo]) -> String {
        let isFR = locale.languageCode == "fr"
        let present = isFR ? "aujourd’hui" : "Present"
        var lines: [String] = [
            GCQDData.ownerName,
            CVData.title.text(locale),
            CVData.location.text(locale),
            "\(GCQDData.email) · \(GCQDData.phone)",
            "https://gcqd.fr · https://github.com/g-cqd · https://www.linkedin.com/in/gcqd · https://aemi.studio",
            "",
            CVData.summary.text(locale),
            "",
            isFR ? "EXPÉRIENCE" : "EXPERIENCE"
        ]
        for exp in CVData.experience {
            lines.append("\(exp.role.text(locale)) — \(exp.org) (\(exp.start) - \(exp.end ?? present))")
            let meta = [exp.kind.text(locale), exp.place?.text(locale)].compactMap(\.self).joined(separator: " · ")
            lines.append("  \(meta)")
            for pt in exp.points { lines.append("  - \(pt.text(locale))") }
        }
        lines.append("")
        lines.append(isFR ? "FORMATION" : "EDUCATION")
        for edu in CVData.education {
            lines.append("\(edu.degree.text(locale)) — \(edu.org) (\(edu.start) - \(edu.end))")
            if let place = edu.place { lines.append("  \(place.text(locale))") }
            if let focus = edu.focus { lines.append("  \(focus.text(locale))") }
            lines.append("  \(edu.topics.text(locale))")
        }
        lines.append("")
        lines.append(isFR ? "COMPÉTENCES" : "SKILLS")
        for (k, v) in CVData.skills {
            lines.append("- \(k.text(locale)): \(v.text(locale))")
        }
        lines.append("")
        lines.append("OPEN SOURCE")
        for key in GCQDData.cvProjects {
            guard let repo = repos[key] else { continue }
            let desc = GCQDData.shortDescriptions[key]?.text(locale) ?? repo.description
            let rel = repo.release.map { " (\($0))" } ?? ""
            lines.append("- \(repo.name)\(rel): \(desc) — https://github.com/\(repo.owner)/\(repo.name)")
        }
        lines.append("")
        lines.append(isFR ? "PRIX & CERTIFICATIONS" : "AWARDS & CERTIFICATIONS")
        for item in CVData.awards {
            lines.append("- \(item.name) (\(item.when.text(locale))): \(item.detail.text(locale))")
        }
        lines.append("")
        lines.append(isFR ? "ENGAGEMENTS" : "INVOLVEMENT")
        for item in CVData.involvement {
            lines.append("- \(item.name) (\(item.when.text(locale))): \(item.detail.text(locale))")
        }
        lines.append("")
        lines.append(isFR ? "LANGUES" : "LANGUAGES")
        for (k, v) in CVData.languages {
            lines.append("- \(k.text(locale)): \(v.text(locale))")
        }
        lines.append("")
        lines.append(isFR ? "CENTRES D’INTÉRÊT" : "INTERESTS")
        lines.append(CVData.interests.text(locale))
        return lines.joined(separator: "\n") + "\n"
    }

    private static func buildJSONResume(locale: LocaleIdentifier, repos: [String: GitHubRepo]) -> JSONResume {
        JSONResume(
            basics: JSONResume.Basics(
                name: GCQDData.ownerName,
                label: CVData.title.text(locale),
                email: GCQDData.email,
                phone: GCQDData.phone,
                url: "https://gcqd.fr",
                summary: CVData.summary.text(locale),
                location: JSONResume.Location(city: locale.languageCode == "fr" ? "Aix-la-Chapelle" : "Aachen", countryCode: "DE"),
                profiles: [
                    JSONResume.Profile(network: "GitHub", username: "g-cqd", url: "https://github.com/g-cqd"),
                    JSONResume.Profile(network: "LinkedIn", username: "gcqd", url: "https://www.linkedin.com/in/gcqd"),
                    JSONResume.Profile(network: "Aemi Studio", username: "aemi-studio", url: "https://aemi.studio")
                ]
            ),
            work: CVData.experience.map { exp in
                JSONResume.Work(
                    name: exp.org,
                    position: exp.role.text(locale),
                    url: exp.url?.text(locale),
                    startDate: exp.start,
                    endDate: exp.end,
                    summary: exp.kind.text(locale),
                    highlights: exp.points.map { $0.text(locale) }
                )
            },
            education: CVData.education.map { edu in
                JSONResume.Education(
                    institution: edu.org,
                    url: edu.url,
                    area: edu.degree.text(locale),
                    startDate: edu.start,
                    endDate: edu.end,
                    courses: edu.topics.text(locale).split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                )
            },
            skills: CVData.skills.map { k, v in
                JSONResume.Skill(
                    name: k.text(locale),
                    keywords: v.text(locale).split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                )
            },
            projects: GCQDData.cvProjects.compactMap { key -> JSONResume.Project? in
                guard let repo = repos[key] else { return nil }
                return JSONResume.Project(
                    name: repo.name,
                    description: GCQDData.shortDescriptions[key]?.text(locale) ?? repo.description,
                    url: "https://github.com/\(repo.owner)/\(repo.name)",
                    version: repo.release
                )
            },
            awards: CVData.awards.map { item in
                JSONResume.Award(title: item.name, date: item.when.text(locale), summary: item.detail.text(locale))
            },
            volunteer: CVData.involvement.map { item in
                JSONResume.Volunteer(
                    organization: item.name,
                    position: item.detail.text(locale),
                    url: item.url,
                    summary: item.when.text(locale)
                )
            },
            languages: CVData.languages.map { k, v in
                JSONResume.Language(language: k.text(locale), fluency: v.text(locale))
            },
            interests: [
                JSONResume.Interest(
                    name: locale.languageCode == "fr" ? "Centres d’intérêt" : "Interests",
                    keywords: CVData.interests.text(locale)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "."))
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespaces) }
                )
            ]
        )
    }
}

private struct JSONResume: Encodable {
    struct Basics: Encodable {
        let name: String
        let label: String
        let email: String
        let phone: String
        let url: String
        let summary: String
        let location: Location
        let profiles: [Profile]
    }
    struct Location: Encodable {
        let city: String
        let countryCode: String
    }
    struct Profile: Encodable {
        let network: String
        let username: String
        let url: String
    }
    struct Work: Encodable {
        let name: String
        let position: String
        let url: String?
        let startDate: String
        let endDate: String?
        let summary: String
        let highlights: [String]
    }
    struct Education: Encodable {
        let institution: String
        let url: String?
        let area: String
        let startDate: String
        let endDate: String
        let courses: [String]
    }
    struct Skill: Encodable {
        let name: String
        let keywords: [String]
    }
    struct Project: Encodable {
        let name: String
        let description: String
        let url: String
        let version: String?
    }
    struct Award: Encodable {
        let title: String
        let date: String
        let summary: String
    }
    struct Volunteer: Encodable {
        let organization: String
        let position: String
        let url: String?
        let summary: String
    }
    struct Language: Encodable {
        let language: String
        let fluency: String
    }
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
