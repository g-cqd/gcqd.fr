internal import ArgumentParser
internal import Esperluette
internal import Foundation

@main
struct GCQDSiteCLI: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "GCQDSite",
        abstract: "Build the bilingual gcqd.fr static site with Esperluette."
    )

    @Option(name: .shortAndLong, help: "Output directory for the built static site.")
    var output: String = "dist"

    @Flag(name: .long, help: "Emit readable debug class names instead of compacted release classes.")
    var debug: Bool = false

    func run() throws {
        let root = FileManager.default.currentDirectoryPath
        let catalogURL = URL(fileURLWithPath: root).appendingPathComponent("Sources/GCQDSite/Localizable.xcstrings")
        let catalog = try StringCatalog.decode(from: Array(try Data(contentsOf: catalogURL)))
        let l10nIssues = catalog.audit(requiredLocales: [.english, .french])
        if !l10nIssues.isEmpty {
            FileHandle.standardError.write(Data("localization audit failed: \(l10nIssues)\n".utf8))
            throw ExitCode.failure
        }

        var catalogs = StringCatalogRegistry()
        catalogs.register(catalog)
        let symbols = try SymbolCache(directoryPath: "\(root)/.esperluette/symbols").loadRegistry()

        var env = EnvironmentValues()
        env.stringCatalogs = catalogs
        env.symbols = symbols

        let ghURL = URL(fileURLWithPath: root).appendingPathComponent("_data/github.json")
        let repos = try JSONDecoder().decode([String: GitHubRepo].self, from: Data(contentsOf: ghURL))
        let redirects = loadRedirects(from: "\(root)/_redirects")

        let entries = try buildPageEntries(root: root, repos: repos)
        let cvExportEntries: [SitemapEntry] = [
            SitemapEntry(section: "cv", path: "/cv.txt", alternates: [.english: "/cv.txt", .french: "/cv.fr.txt"]),
            SitemapEntry(section: "cv", path: "/cv.fr.txt", alternates: [.english: "/cv.txt", .french: "/cv.fr.txt"]),
            SitemapEntry(section: "cv", path: "/cv.json", alternates: [.english: "/cv.json", .french: "/cv.fr.json"]),
            SitemapEntry(section: "cv", path: "/cv.fr.json", alternates: [.english: "/cv.json", .french: "/cv.fr.json"])
        ]
        let config = SiteBuildConfig(
            title: GCQDData.ownerName,
            summary: "iOS engineer working in Swift across iOS, macOS, developer tools and interface design.",
            siteHost: "gcqd.fr",
            siteBaseURL: "https://gcqd.fr",
            mode: debug ? .debug : .release,
            baseStyles: GCQDStyles.rules,
            environment: env,
            redirects: redirects,
            additionalKnownPaths: ["/assets/images/attached/18/11/29/wordlite_opt.png"],
            additionalSitemapEntries: cvExportEntries
        )

        let outPath = URL(fileURLWithPath: root).appendingPathComponent(output).path
        let report = try SiteBuilder.build(pages: entries, config: config, outputDirectory: outPath)
        try CVExporter.writeExports(to: outPath)
        try copyStaticAssets(root: root, output: outPath)

        for finding in report.auditFindings {
            print("[\(finding.severity)] \(finding.path) (\(finding.rule)): \(finding.message)")
        }
        print("Built gcqd.fr -> \(output)/ (\(entries.count) pages, \(report.emittedFiles.count) emitted files, \(report.auditFindings.count) findings)")
        if report.hasErrors {
            throw ExitCode.failure
        }
    }

    private func buildPageEntries(root: String, repos: [String: GitHubRepo]) throws -> [SitePageEntry] {
        var entries: [SitePageEntry] = []
        for locale in [LocaleIdentifier.english, LocaleIdentifier.french] {
            let isFR = locale.languageCode == "fr"
            let homeRoute = RouteContext(
                siteHost: "gcqd.fr",
                siteBaseURL: "https://gcqd.fr",
                path: isFR ? "/fr/" : "/",
                locale: locale,
                alternateLocales: [.english: "/", .french: "/fr/"]
            )
            entries.append(SitePageEntry(GCQDHomePage(locale: locale, repos: repos), route: homeRoute, section: "pages"))

            let cvRoute = RouteContext(
                siteHost: "gcqd.fr",
                siteBaseURL: "https://gcqd.fr",
                path: isFR ? "/fr/cv" : "/cv",
                locale: locale,
                alternateLocales: [.english: "/cv", .french: "/fr/cv"]
            )
            entries.append(SitePageEntry(GCQDCVPage(locale: locale, repos: repos, atsMode: false), route: cvRoute, section: "cv"))

            let atsRoute = RouteContext(
                siteHost: "gcqd.fr",
                siteBaseURL: "https://gcqd.fr",
                path: isFR ? "/fr/cv/ats" : "/cv/ats",
                locale: locale,
                alternateLocales: [.english: "/cv/ats", .french: "/fr/cv/ats"]
            )
            entries.append(SitePageEntry(GCQDCVPage(locale: locale, repos: repos, atsMode: true), route: atsRoute, section: "cv"))
        }

        let archiveRoute = RouteContext(siteHost: "gcqd.fr", siteBaseURL: "https://gcqd.fr", path: "/archive", locale: .english)
        entries.append(SitePageEntry(GCQDArchivePage(), route: archiveRoute, section: "archive"))

        for post in GCQDData.archivedPosts {
            let rawPath = URL(fileURLWithPath: root).appendingPathComponent("_posts/\(post.file)")
            let raw = try String(contentsOf: rawPath, encoding: .utf8)
            let cleaned = preprocessLegacyJekyll(raw)
            let route = RouteContext(siteHost: "gcqd.fr", siteBaseURL: "https://gcqd.fr", path: post.routePath, locale: .english)
            entries.append(
                SitePageEntry(GCQDArticlePage(post: post, markdownBody: cleaned), route: route, section: "archive", lastModified: post.date)
            )
        }
        let notFoundRoute = RouteContext(siteHost: "gcqd.fr", siteBaseURL: "https://gcqd.fr", path: "/404.html", locale: .english)
        entries.append(SitePageEntry(GCQDNotFoundPage(), route: notFoundRoute, section: "error"))
        return entries
    }

    /// Cleans Jekyll-only liquid tags (`{% include image-caption.html ... %}`, `{:target="_blank"}`)
    /// so archived `_posts/*.md` files render cleanly through `AemiMarkdown`.
    private func preprocessLegacyJekyll(_ raw: String) -> String {
        var lines: [String] = []
        for line in raw.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("{%") && trimmed.hasSuffix("%}") { continue }
            if trimmed.hasPrefix("<div ") || trimmed == "</div>" { continue }
            if trimmed.contains("/assets/images/attached/18/11/29/wordlite_opt.png") {
                lines.append(#"<a href="https://www.planethoster.com/en/World-Lite" target="_blank" rel="noopener noreferrer"><img src="/assets/images/attached/18/11/29/wordlite_opt.png" alt="PlanetHoster World-Lite" width="1200" height="720" loading="lazy"></a>"#)
                continue
            }
            let clean = String(line)
                .replacingOccurrences(of: #"{:target="_blank"}"#, with: "")
                .replacingOccurrences(of: #"{: target="_blank"}"#, with: "")
            lines.append(clean)
        }
        return lines.joined(separator: "\n")
    }

    private func loadRedirects(from path: String) -> [RedirectRule] {
        guard let raw = try? String(contentsOfFile: path, encoding: .utf8) else { return [] }
        return raw.split(separator: "\n").compactMap { line -> RedirectRule? in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { return nil }
            let parts = trimmed.split(whereSeparator: { $0 == " " || $0 == "\t" })
            guard parts.count >= 2 else { return nil }
            let status = parts.count >= 3 ? (Int(parts[2]) ?? 301) : 301
            return RedirectRule(from: String(parts[0]), to: String(parts[1]), status: status)
        }
    }

    private func copyStaticAssets(root: String, output: String) throws {
        let fm = FileManager.default
        let copies: [(String, String)] = [
            ("\(root)/assets", "\(output)/assets"),
            ("\(root)/favicon.ico", "\(output)/favicon.ico"),
            ("\(root)/.well-known", "\(output)/.well-known")
        ]
        for (src, dst) in copies where fm.fileExists(atPath: src) {
            if fm.fileExists(atPath: dst) { try fm.removeItem(atPath: dst) }
            try fm.copyItem(atPath: src, toPath: dst)
        }
    }
}
