internal import Esperluette
internal import Foundation

/// Machine-readable project indexing artifacts for `gcqd.fr`:
/// - `/api/projects.json`: full ranked catalog of public `g-cqd` GitHub repositories + live services (`apple-docs.everest.mt`)
/// - Schema.org `@graph` JSON-LD (`WebApplication` for `apple-docs.everest.mt` + `ItemList` of `SoftwareSourceCode`)
/// - `llms.txt` custom sections (`Live Services` + `Open-Source Projects`)
/// - Static IndexNow verification key file (`/<indexNowKey>.txt`)
enum ProjectCatalogExports {
    /// Deterministic static IndexNow verification key for `gcqd.fr` (public by IndexNow spec).
    static let indexNowKey = "e7a9c4b2f8d14a609c3b7e2f5a1d8c04"

    private struct CatalogDocument: Encodable {
        let generatedAt: String
        let owner: String
        let profileURL: String
        let services: [ServiceEntry]
        let repositories: [RepoEntry]

        enum CodingKeys: String, CodingKey {
            case generatedAt = "generated_at"
            case owner
            case profileURL = "profile_url"
            case services
            case repositories
        }
    }

    private struct ServiceEntry: Encodable {
        let name: String
        let url: String
        let description: String
        let repository: String
        let llmsTxt: String?
        let mcpServerCard: String?
        let apiCatalog: String?

        enum CodingKeys: String, CodingKey {
            case name, url, description, repository
            case llmsTxt = "llms_txt"
            case mcpServerCard = "mcp_server_card"
            case apiCatalog = "api_catalog"
        }
    }

    private struct RepoEntry: Encodable {
        let rank: Int
        let name: String
        let fullName: String
        let description: String
        let repositoryURL: String
        let homepage: String?
        let primaryLanguage: String?
        let languages: [String]
        let stars: Int
        let release: String?
        let pushedAt: String
        let topics: [String]
        let license: String?

        enum CodingKeys: String, CodingKey {
            case rank, name, description, homepage, languages, stars, release, topics, license
            case fullName = "full_name"
            case repositoryURL = "repository_url"
            case primaryLanguage = "primary_language"
            case pushedAt = "pushed_at"
        }
    }

    static func writeArtifacts(repos: [String: GitHubRepo], outputDirectory: String) throws {
        let ranked = SiteContent.rankedRepos(from: repos)
        let doc = CatalogDocument(
            generatedAt: ISO8601DateFormatter().string(from: Date()),
            owner: SiteContent.shared.ownerName,
            profileURL: "https://github.com/g-cqd",
            services: [
                ServiceEntry(
                    name: "Apple Developer Documentation Mirror",
                    url: "https://apple-docs.everest.mt",
                    description:
                        "Public searchable mirror, REST API, and MCP server for Apple developer documentation, SF Symbols, and WWDC transcripts.",
                    repository: "https://github.com/g-cqd/apple-docs",
                    llmsTxt: "https://apple-docs.everest.mt/llms.txt",
                    mcpServerCard: "https://apple-docs.everest.mt/.well-known/mcp/server-card.json",
                    apiCatalog: "https://apple-docs.everest.mt/.well-known/api-catalog"
                ),
                ServiceEntry(
                    name: "Aemi Studio",
                    url: "https://aemi.studio",
                    description: "Independent Apple-platform app studio (Cami, Nad, Stations, Pasitea, Bilbary).",
                    repository: "https://github.com/Aemi-Studio",
                    llmsTxt: "https://aemi.studio/llms.txt",
                    mcpServerCard: "https://aemi.studio/.well-known/mcp/server-card.json",
                    apiCatalog: "https://aemi.studio/.well-known/api-catalog"
                )
            ],
            repositories: ranked.enumerated()
                .map { idx, entry in
                    RepoEntry(
                        rank: idx + 1,
                        name: entry.repo.name,
                        fullName: entry.key,
                        description: entry.repo.description,
                        repositoryURL: entry.repo.githubURL,
                        homepage: entry.repo.homepage,
                        primaryLanguage: entry.repo.primaryLanguage,
                        languages: entry.repo.languages.sorted { $0.value > $1.value }.map(\.key),
                        stars: entry.repo.stars ?? 0,
                        release: entry.repo.release,
                        pushedAt: entry.repo.pushed,
                        topics: entry.repo.topics ?? [],
                        license: entry.repo.license
                    )
                }
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let apiDir = URL(fileURLWithPath: outputDirectory).appendingPathComponent("api")
        try FileManager.default.createDirectory(at: apiDir, withIntermediateDirectories: true)
        try encoder.encode(doc).write(to: apiDir.appendingPathComponent("projects.json"), options: .atomic)

        let keyURL = URL(fileURLWithPath: outputDirectory).appendingPathComponent("\(indexNowKey).txt")
        try Data("\(indexNowKey)\n".utf8).write(to: keyURL, options: .atomic)
    }

    static func llmsSections(repos: [String: GitHubRepo]) -> [LLMsSection] {
        let ranked = SiteContent.rankedRepos(from: repos)
        let services = LLMsSection(
            heading: "Live Services",
            links: [
                LLMsSection.Link(
                    "Apple Developer Documentation (apple-docs.everest.mt)",
                    url: "https://apple-docs.everest.mt/",
                    summary:
                        "Public searchable mirror, API, and MCP server for Apple developer docs & SF Symbols (llms.txt: https://apple-docs.everest.mt/llms.txt, repo: https://github.com/g-cqd/apple-docs)."
                ),
                LLMsSection.Link(
                    "Aemi Studio (aemi.studio)",
                    url: "https://aemi.studio/",
                    summary:
                        "Independent iOS & macOS app studio (Cami, Nad, Stations, Pasitea, Bilbary — llms.txt: https://aemi.studio/llms.txt)."
                ),
                LLMsSection.Link(
                    "Full Projects JSON Catalog",
                    url: "https://gcqd.fr/api/projects.json",
                    summary: "Machine-readable ranked index of all \(ranked.count) public repositories on GitHub."
                )
            ]
        )
        let repoLinks = ranked.map { _, repo -> LLMsSection.Link in
            var bits: [String] = [repo.description]
            if let lang = repo.primaryLanguage { bits.append("[\(lang)]") }
            if let stars = repo.stars, stars > 0 { bits.append("★\(stars)") }
            if let home = repo.homepage { bits.append("Live: \(home)") }
            return LLMsSection.Link(repo.name, url: repo.githubURL, summary: bits.joined(separator: " "))
        }
        return [
            services,
            LLMsSection(heading: "Open-Source Projects (GitHub)", links: repoLinks)
        ]
    }

    static func catalogJSONLD(repos: [String: GitHubRepo]) -> String? {
        let ranked = SiteContent.rankedRepos(from: repos)
        let author: [String: Any] = [
            "@type": "Person",
            "name": SiteContent.shared.ownerName,
            "url": "https://gcqd.fr"
        ]
        let appleDocsApp: [String: Any] = [
            "@type": "WebApplication",
            "name": "Apple Developer Documentation Mirror",
            "url": "https://apple-docs.everest.mt",
            "applicationCategory": "DeveloperApplication",
            "operatingSystem": "Web",
            "description":
                "Public searchable mirror, REST API, and MCP server for Apple developer documentation, SF Symbols, and WWDC transcripts.",
            "codeRepository": "https://github.com/g-cqd/apple-docs",
            "creator": author
        ]
        let items: [[String: Any]] = ranked.enumerated()
            .map { idx, entry in
                var code: [String: Any] = [
                    "@type": "SoftwareSourceCode",
                    "name": entry.repo.name,
                    "description": entry.repo.description,
                    "codeRepository": entry.repo.githubURL,
                    "dateModified": entry.repo.pushed,
                    "author": author
                ]
                if let home = entry.repo.homepage { code["url"] = home }
                if let lang = entry.repo.primaryLanguage { code["programmingLanguage"] = lang }
                return [
                    "@type": "ListItem",
                    "position": idx + 1,
                    "item": code
                ]
            }
        let itemList: [String: Any] = [
            "@type": "ItemList",
            "name": "Open-Source Projects by \(SiteContent.shared.ownerName)",
            "numberOfItems": items.count,
            "itemListElement": items
        ]
        let graph: [String: Any] = [
            "@context": "https://schema.org",
            "@graph": [appleDocsApp, itemList]
        ]
        guard
            let data = try? JSONSerialization.data(
                withJSONObject: graph,
                options: [.sortedKeys, .withoutEscapingSlashes]
            ),
            let json = String(data: data, encoding: .utf8)
        else { return nil }
        return json.replacingOccurrences(of: "</", with: "<\\/")
    }
}
