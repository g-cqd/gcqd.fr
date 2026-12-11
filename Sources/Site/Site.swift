internal import Esperluette
internal import Foundation

@main
struct GCQDSite: Site {
    var configuration: SiteConfiguration {
        let site = SiteContent.shared
        let cvFiles = [("cv", "pdf"), ("cv-ats", "pdf"), ("cv", "txt"), ("cv", "json")]
        let cvArtifacts = cvFiles.flatMap { stem, ext -> [SitemapEntry] in
            let alts: [LocaleIdentifier: String] = [.english: "/\(stem).\(ext)", .french: "/\(stem).fr.\(ext)"]
            return [
                SitemapEntry(section: "cv", path: "/\(stem).\(ext)", alternates: alts),
                SitemapEntry(section: "cv", path: "/\(stem).fr.\(ext)", alternates: alts)
            ]
        }
        return SiteConfiguration(
            title: site.ownerName,
            summary:
                "Software engineer and interface designer working in Swift across iOS, macOS, and developer tools.",
            host: "gcqd.fr",
            locales: [.english, .french],
            styleSheet: SiteTheme.styleSheet
        ) {
            $0.hosting = .cloudflarePages
            $0.additionalKnownPaths = [
                "/assets/images/attached/18/11/29/wordlite_opt.png",
                "/cv.pdf", "/cv.fr.pdf", "/cv-ats.pdf", "/cv-ats.fr.pdf",
                "/api/projects.json", "/\(ProjectCatalogExports.indexNowKey).txt"
            ]
            $0.additionalSitemapEntries = cvArtifacts
            $0.agentDiscovery = SiteAgentDiscovery.config(ownerName: site.ownerName)
            $0.features.optimizeSVGs = true
        }
    }

    @SiteStoreBuilder
    var stores: [SiteStoreRegistration] {
        GitHubReposStore.self
        GitHubProfileStore.self
        ArchivedPostsStore.self
    }

    func configureBuild(_ configuration: inout SiteConfiguration, in context: SiteBuildContext) throws {
        configuration.additionalLLMsSections = ProjectCatalogExports.llmsSections(
            repos: context.store(GitHubReposStore.self)
        )
    }

    func routes(in _: SiteBuildContext) throws -> [SitePageEntry] {
        HomePage()
        ProjectsPage()
        CVPage()
            .children {
                CVATSPage()
            }
        ArchivePage()
            .children {
                Pages(from: ArchivedPostsStore.self) { document in
                    ArticlePage(document: document)
                }
            }
        NotFoundPage()
    }

    func artifacts(in context: SiteBuildContext) throws -> [SiteArtifact] {
        let repos = context.store(GitHubReposStore.self)
        let site = SiteContent.shared
        let cacheDir = "\(context.rootDirectory)/.esperluette/pdfs"
        let pdfSpecs: [(route: String, file: String, includePhone: Bool)] = [
            ("\(CVPage.routePath)/", "cv.pdf", false),
            ("\(CVATSPage.routePath)/", "cv-ats.pdf", true),
            ("/fr\(CVPage.routePath)/", "cv.fr.pdf", false),
            ("/fr\(CVATSPage.routePath)/", "cv-ats.fr.pdf", true)
        ]

        SiteArtifact.mergeDirectory(source: ".well-known", destination: ".well-known")
        SiteArtifact.custom { ctx in
            try CVExports.write(to: ctx.outputDirectory, repos: repos)
            try ProjectCatalogExports.writeArtifacts(repos: repos, outputDirectory: ctx.outputDirectory)
        }
        SiteArtifact.openGraph(SiteOpenGraph.cards(in: context, repos: repos))
        SiteArtifact.cachedPDFs(cacheDirectory: ".esperluette/pdfs") { base in
            pdfSpecs.map { spec in
                var required = [site.ownerName, "Maintastic", "Ask"]
                if spec.includePhone { required.append(site.phone) }
                return PDFExportJob(
                    sourceURL: "\(base)\(spec.route)",
                    outputPath: "\(cacheDir)/\(spec.file)",
                    requiredSubstrings: required
                )
            }
        }
    }
}
