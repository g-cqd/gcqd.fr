internal import Esperluette
internal import Foundation

struct LocalizedPair: Decodable, Sendable, Hashable {
    let en: String
    let fr: String

    func text(_ locale: LocaleIdentifier) -> String {
        locale.languageCode == "fr" ? fr : en
    }
}

struct GitHubRepo: Decodable, Sendable, Hashable {
    let owner: String
    let name: String
    let description: String
    let release: String?
    let pushed: String
    let stars: Int?
    let weekly: [Int]?
    let languages: [String: Int]

    enum CodingKeys: String, CodingKey {
        case owner, name, description, release, pushed, stars, languages
        case weekly = "weekly_commits"
    }
}

struct WorkItem: Decodable, Sendable, Hashable {
    let org: String
    let role: LocalizedPair
    let start: String
    let end: String?
    let url: LocalizedPair
}

struct SocialItem: Decodable, Sendable, Hashable {
    let name: String
    let handle: String
    let url: String
    let isMe: Bool
}

struct ArtifactItem: Decodable, Sendable, Hashable {
    let name: String
    let years: String
    let url: String
}

struct ArchivedPostMeta: Decodable, Sendable, Hashable {
    let file: String
    let date: String
    let displayDate: String?
    let title: String
    let description: String
    let routePath: String
    let thumbnailSVG: String?
    let locale: String

    var localeIdentifier: LocaleIdentifier { LocaleIdentifier(locale) }

    var ogSlug: String {
        let trimmed = routePath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return "post-\(trimmed.replacingOccurrences(of: "/", with: "-").lowercased())"
    }
}

struct SiteContent: Decodable, Sendable {
    let ownerName: String
    let email: String
    let phone: String
    let nowRepos: [String]
    let swiftToolingRepos: [String]
    let aemiPackagesRepos: [String]
    let appRepos: [String]
    let cvProjects: [String]
    let languageColors: [String: String]
    let shortDescriptions: [String: LocalizedPair]
    let work: [WorkItem]
    let socials: [SocialItem]
    let archivedPosts: [ArchivedPostMeta]
    let artifacts: [ArtifactItem]

    static let shared: SiteContent = loadResource("site")

    static func loadResource<T: Decodable>(_ name: String) -> T {
        guard
            let url = Bundle.module.url(forResource: name, withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode(T.self, from: data)
        else {
            preconditionFailure("Missing or malformed bundled resource \(name).json")
        }
        return decoded
    }

    static func loadGitHubSnapshot(root: String) -> [String: GitHubRepo] {
        let url = URL(fileURLWithPath: root).appendingPathComponent("_data/github.json")
        guard
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode([String: GitHubRepo].self, from: data)
        else { return [:] }
        return decoded
    }

    func personEntity(locale: LocaleIdentifier) -> SchemaPerson {
        let city = locale.languageCode == "fr" ? "Aix-la-Chapelle" : "Aachen"
        return SchemaPerson(
            name: ownerName,
            jobTitle: CVContent.shared.title.text(locale),
            url: "https://gcqd.fr",
            email: "mailto:\(email)",
            address: SchemaPostalAddress(locality: city, country: "DE"),
            worksFor: .organization(name: "Maintastic", url: "https://www.maintastic.com/"),
            sameAs: [
                "https://github.com/g-cqd",
                "https://www.linkedin.com/in/gcqd",
                "https://bsky.app/profile/gcqd.fr",
                "https://mastodon.social/@gcqd",
                "https://aemi.studio"
            ]
        )
    }

    func parseISODate(_ iso: String) -> Date? {
        let parts = iso.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var comps = DateComponents()
        comps.calendar = Calendar(identifier: .gregorian)
        comps.timeZone = TimeZone(secondsFromGMT: 0)
        comps.year = parts[0]
        comps.month = parts[1]
        comps.day = parts[2]
        comps.hour = 12
        return comps.date
    }
}
