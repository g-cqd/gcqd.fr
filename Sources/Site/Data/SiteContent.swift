internal import Esperluette
internal import Foundation

struct LocalizedPair: Decodable, Sendable, Hashable {
    let en: String
    let fr: String

    func text(_ locale: LocaleIdentifier) -> String {
        locale.languageCode == "fr" ? fr : en
    }
}

struct GitHubProfile: Decodable, Sendable, Hashable {
    let publicRepos: Int

    enum CodingKeys: String, CodingKey {
        case publicRepos = "public_repos"
    }
}

struct GitHubRepo: Decodable, Sendable, Hashable {
    let owner: String
    let name: String
    let description: String
    let homepage: String?
    let topics: [String]?
    let license: String?
    let release: String?
    let pushed: String
    let stars: Int?
    let weekly: [Int]?
    let languages: [String: Int]

    enum CodingKeys: String, CodingKey {
        case owner, name, description, homepage, topics, license, release, pushed, stars, languages
        case weekly = "weekly_commits"
    }

    init(
        owner: String,
        name: String,
        description: String,
        homepage: String? = nil,
        topics: [String]? = nil,
        license: String? = nil,
        release: String?,
        pushed: String,
        stars: Int?,
        weekly: [Int]?,
        languages: [String: Int]
    ) {
        self.owner = owner
        self.name = name
        self.description = description
        self.homepage = homepage
        self.topics = topics
        self.license = license
        self.release = release
        self.pushed = pushed
        self.stars = stars
        self.weekly = weekly
        self.languages = languages
    }

    var githubURL: String { "https://github.com/\(owner)/\(name)" }

    var primaryLanguage: String? {
        languages.max(by: { $0.value < $1.value })?.key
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

struct ArchivedPostMeta: Decodable, SiteRoute {
    let file: String
    let date: String
    let displayDate: String?
    let title: String
    let description: String
    let routePath: String
    let thumbnailSVG: String?
    let locale: String

    var isLocalized: Bool { false }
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
    let languageColors: [String: String]
    let shortDescriptions: [String: LocalizedPair]
    let work: [WorkItem]
    let socials: [SocialItem]
    let archivedPosts: [ArchivedPostMeta]
    let artifacts: [ArtifactItem]

    static let shared: SiteContent = loadResource("site")
    static let featuredRepoLimit = 8
    private static let excludedRepoNames: Set<String> = [
        "gcqd.fr", "g-cqd", "aemiswift", "aemiutilities", "aemiui", "aemiglass"
    ]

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

    static func loadGitHubProfile(root: String) -> GitHubProfile? {
        let url = URL(fileURLWithPath: root).appendingPathComponent("_data/github-profile.json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(GitHubProfile.self, from: data)
    }

    /// Deterministically ranks all eligible `g-cqd` public repositories by recency × stars × recent activity
    /// relative to the newest push in the snapshot.
    static func rankedRepos(from repos: [String: GitHubRepo]) -> [(key: String, repo: GitHubRepo)] {
        let candidates = repos.compactMap { key, repo -> (key: String, repo: GitHubRepo, pushedDate: Date)? in
            guard
                repo.owner == "g-cqd",
                !excludedRepoNames.contains(repo.name.lowercased()),
                !repo.description.isEmpty,
                !repo.description.hasPrefix("Read-only compatibility mirror"),
                let date = parseISO8601(repo.pushed)
            else { return nil }
            return (key, repo, date)
        }
        guard let referenceDate = candidates.map(\.pushedDate).max() else { return [] }

        let scored = candidates.map { entry -> (score: Double, key: String, repo: GitHubRepo) in
            let days = max(0.0, referenceDate.timeIntervalSince(entry.pushedDate) / 86_400.0)
            let recency = pow(0.5, days / 90.0)
            let stars = Double(max(0, entry.repo.stars ?? 0))
            let starWeight = 1.0 + 0.25 * log1p(stars)
            let weekly = entry.repo.weekly ?? []
            let recent12w = weekly.suffix(12).reduce(0, +)
            let year52w = weekly.reduce(0, +)
            let activity = (recent12w + year52w) > 0 ? log1p(Double(recent12w * 2 + year52w)) : 1.0
            return (recency * starWeight * activity, entry.key, entry.repo)
        }
        return
            scored
            .sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                if lhs.repo.pushed != rhs.repo.pushed { return lhs.repo.pushed > rhs.repo.pushed }
                if (lhs.repo.stars ?? 0) != (rhs.repo.stars ?? 0) {
                    return (lhs.repo.stars ?? 0) > (rhs.repo.stars ?? 0)
                }
                return lhs.repo.name < rhs.repo.name
            }
            .map { (key: $0.key, repo: $0.repo) }
    }

    /// Returns the top `limit` (default 8) ranked repositories for Home's "Working on" and CV's "Open source".
    static func curatedRepos(
        from repos: [String: GitHubRepo],
        limit: Int = featuredRepoLimit
    ) -> [(key: String, repo: GitHubRepo)] {
        Array(rankedRepos(from: repos).prefix(limit))
    }

    private static func parseISO8601(_ value: String) -> Date? {
        try? Date.ISO8601FormatStyle().parse(value)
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
                "https://aemi.studio",
                "https://apple-docs.everest.mt"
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
