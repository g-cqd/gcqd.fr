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
            identity: SiteIdentity(
                title: site.ownerName,
                summary:
                    "Software engineer and interface designer working in Swift across iOS, macOS, and developer tools.",
                host: "gcqd.fr",
                baseURL: "https://gcqd.fr"
            ),
            styleSheet: SiteTheme.styleSheet
        ) {
            $0.defaultLocale = .english
            $0.supportedLocales = [.english, .french]
            $0.hosting = .cloudflarePages
            $0.additionalKnownPaths = [
                "/assets/images/attached/18/11/29/wordlite_opt.png",
                "/cv.pdf", "/cv.fr.pdf", "/cv-ats.pdf", "/cv-ats.fr.pdf",
                "/api/projects.json", "/\(ProjectCatalogExports.indexNowKey).txt"
            ]
            $0.additionalSitemapEntries = cvArtifacts
            $0.additionalLLMsSections = ProjectCatalogExports.llmsSections(
                repos: SiteContent.loadGitHubSnapshot(root: FileManager.default.currentDirectoryPath)
            )
            $0.agentDiscovery = SiteAgentDiscovery.config(ownerName: site.ownerName)
            $0.features.optimizeSVGs = true
        }
    }

    func routes(in context: SiteBuildContext) throws -> [SitePageEntry] {
        let repos = SiteContent.loadGitHubSnapshot(root: context.rootDirectory)
        let publicRepoCount = SiteContent.loadGitHubProfile(root: context.rootDirectory)?.publicRepos ?? repos.count
        context.localizedEntries(basePath: "/", section: "pages") {
            HomePage(locale: $0, repos: repos, publicRepoCount: publicRepoCount)
        }
        context.localizedEntries(basePath: "/projects", section: "pages") {
            ProjectsPage(locale: $0, repos: repos)
        }
        context.localizedEntries(basePath: "/about", section: "cv") { CVPage(locale: $0, repos: repos) }
        context.localizedEntries(basePath: "/cv/ats", section: "cv") {
            CVATSPage(model: CVViewModel(locale: $0, repos: repos, ats: true), locale: $0)
        }
        SitePageEntry(ArchivePage(), route: context.route("/archive", locale: .english), section: "archive")

        for post in SiteContent.shared.archivedPosts {
            let mdURL = URL(fileURLWithPath: context.rootDirectory).appendingPathComponent("_posts/\(post.file)")
            let body = try String(contentsOf: mdURL, encoding: .utf8)
            SitePageEntry(
                ArticlePage(post: post, markdownBody: body, assetsRoot: context.rootDirectory),
                route: context.route(post.routePath, locale: post.localeIdentifier),
                section: "archive",
                lastModified: post.date
            )
        }
        SitePageEntry(NotFoundPage(), route: context.route("/404.html"), section: "error")
    }

    func artifacts(in context: SiteBuildContext) throws -> [SiteArtifact] {
        let repos = SiteContent.loadGitHubSnapshot(root: context.rootDirectory)
        let site = SiteContent.shared
        let cacheDir = "\(context.rootDirectory)/.esperluette/pdfs"
        let pdfSpecs: [(route: String, file: String, includePhone: Bool)] = [
            ("/about/", "cv.pdf", false),
            ("/cv/ats/", "cv-ats.pdf", true),
            ("/fr/about/", "cv.fr.pdf", false),
            ("/fr/cv/ats/", "cv-ats.fr.pdf", true)
        ]

        SiteArtifact.mergeDirectory(source: "assets", destination: "assets")
        SiteArtifact.copyItem(source: "favicon.ico", destination: "favicon.ico")
        SiteArtifact.copyItem(source: "favicon.svg", destination: "favicon.svg")
        SiteArtifact.copyItem(source: "apple-touch-icon.png", destination: "apple-touch-icon.png")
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
