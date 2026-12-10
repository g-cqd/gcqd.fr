internal import Esperluette

enum SiteAgentDiscovery {
    static func config(ownerName: String) -> AgentDiscoveryConfig {
        AgentDiscoveryConfig {
            $0.serverName = "gcqd-fr"
            $0.serverVersion = "1.0.0"
            $0.skills = [
                AgentSkillSpec(
                    name: "read-profile-and-cv",
                    description:
                        "Read the bilingual CV and engineering profile in Markdown, plain text, or JSON Resume format.",
                    markdown: """
                        ---
                        name: read-profile-and-cv
                        description: Read the bilingual CV and engineering profile in Markdown, plain text, or JSON Resume format.
                        ---

                        # Read Profile and CV

                        ## Structured CV Exports

                        - English JSON Resume: `https://gcqd.fr/cv.json`
                        - French JSON Resume: `https://gcqd.fr/cv.fr.json`
                        - English plain text CV: `https://gcqd.fr/cv.txt`
                        - French plain text CV: `https://gcqd.fr/cv.fr.txt`

                        ## Markdown Content Negotiation

                        Request `https://gcqd.fr/` or `https://gcqd.fr/cv` (or `/fr/` and `/fr/cv`) with `Accept: text/markdown` to retrieve the clean Markdown twin.

                        ## MCP Tools

                        Call `read_page` with `{"path": "/about"}` or `list_pages` on `https://gcqd.fr/mcp`.
                        """
                            + "\n"
                ),
                AgentSkillSpec(
                    name: "browse-work-and-archive",
                    description:
                        "Inspect open-source Swift packages, projects, and archived technical articles on gcqd.fr.",
                    markdown: """
                        ---
                        name: browse-work-and-archive
                        description: Inspect open-source Swift packages, projects, and archived technical articles on gcqd.fr.
                        ---

                        # Browse Work and Archive

                        - Full page index: `https://gcqd.fr/api/pages.json`
                        - Markdown index: `https://gcqd.fr/llms.txt`
                        - Archive index (Markdown): `https://gcqd.fr/archive` with `Accept: text/markdown`
                        - Search via MCP: call `search_pages` on `https://gcqd.fr/mcp` with a keyword query
                        """
                            + "\n"
                )
            ]
            $0.mcpQueries = [
                "read \(ownerName)'s CV and work experience",
                "search open-source Swift projects and articles on gcqd.fr",
                "list all English and French pages on gcqd.fr"
            ]
            $0.apiQueries = [
                "fetch the machine-readable page index for gcqd.fr",
                "check the health status and OpenAPI schema of gcqd.fr"
            ]
            $0.llmsQueries = [
                "get a summary of \(ownerName)'s background and links to every page",
                "find Markdown versions of the CV, Apple Docs mirror, and open-source projects on gcqd.fr"
            ]
            $0.extraCatalogEntries = appleDocsCatalogEntries
        }
    }

    private static var appleDocsCatalogEntries: [AgentCatalogLink] {
        [
            AgentCatalogLink(
                identifier: "urn:air:apple-docs.everest.mt:mcp",
                displayName: "Apple Developer Documentation MCP Server",
                mediaType: "application/vnd.mcp.server-card+json",
                url: "https://apple-docs.everest.mt/.well-known/mcp/server-card.json",
                representativeQueries: [
                    "search Apple developer documentation for SwiftUI, UIKit, Metal, and Foundation",
                    "look up SF Symbols and WWDC transcripts"
                ]
            ),
            AgentCatalogLink(
                identifier: "urn:air:apple-docs.everest.mt:llms",
                displayName: "Apple Developer Documentation llms.txt",
                mediaType: #"text/markdown; profile="urn:air:agent-skills""#,
                url: "https://apple-docs.everest.mt/llms.txt",
                representativeQueries: [
                    "browse the public Apple Developer Documentation mirror at apple-docs.everest.mt",
                    "find Markdown endpoints for Apple framework docs, HIG, and WWDC sessions"
                ]
            )
        ]
    }
}
