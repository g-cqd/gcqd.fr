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

    @Flag(name: .long, help: "Regenerate CV and ATS PDFs via macOS WebKit into dist/ and .esperluette/pdfs/.")
    var generatePdfs: Bool = false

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
            SitemapEntry(section: "cv", path: "/cv.pdf", alternates: [.english: "/cv.pdf", .french: "/cv.fr.pdf"]),
            SitemapEntry(section: "cv", path: "/cv.fr.pdf", alternates: [.english: "/cv.pdf", .french: "/cv.fr.pdf"]),
            SitemapEntry(section: "cv", path: "/cv-ats.pdf", alternates: [.english: "/cv-ats.pdf", .french: "/cv-ats.fr.pdf"]),
            SitemapEntry(section: "cv", path: "/cv-ats.fr.pdf", alternates: [.english: "/cv-ats.pdf", .french: "/cv-ats.fr.pdf"]),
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
            additionalKnownPaths: [
                "/assets/images/attached/18/11/29/wordlite_opt.png",
                "/cv.pdf", "/cv.fr.pdf", "/cv-ats.pdf", "/cv-ats.fr.pdf"
            ],
            additionalSitemapEntries: cvExportEntries
        )

        let outPath = URL(fileURLWithPath: root).appendingPathComponent(output).path
        let report = try SiteBuilder.build(pages: entries, config: config, outputDirectory: outPath)
        try CVExporter.writeExports(to: outPath, repos: repos)
        try copyStaticAssets(root: root, output: outPath)
        try generateOpenGraphImages(output: outPath, repos: repos)
        try syncOrGeneratePDFs(root: root, output: outPath)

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
        entries.append(SitePageEntry(GCQDArchivePage(posts: GCQDData.archivedPosts), route: archiveRoute, section: "archive"))

        for post in GCQDData.archivedPosts + GCQDData.archived2019Posts {
            let rawPath = URL(fileURLWithPath: root).appendingPathComponent("_posts/\(post.file)")
            let raw = try String(contentsOf: rawPath, encoding: .utf8)
            let cleaned = preprocessLegacyJekyll(raw)
            let route = RouteContext(siteHost: "gcqd.fr", siteBaseURL: "https://gcqd.fr", path: post.routePath, locale: post.locale)
            entries.append(
                SitePageEntry(GCQDArticlePage(post: post, markdownBody: cleaned), route: route, section: "archive", lastModified: post.date)
            )
        }
        let notFoundRoute = RouteContext(siteHost: "gcqd.fr", siteBaseURL: "https://gcqd.fr", path: "/404.html", locale: .english)
        entries.append(SitePageEntry(GCQDNotFoundPage(), route: notFoundRoute, section: "error"))
        return entries
    }

    private func syncOrGeneratePDFs(root: String, output: String) throws {
        let fm = FileManager.default
        let cacheDir = "\(root)/.esperluette/pdfs"
        let pdfNames = ["cv.pdf", "cv-ats.pdf", "cv.fr.pdf", "cv-ats.fr.pdf"]
        let allCached = pdfNames.allSatisfy { fm.fileExists(atPath: "\(cacheDir)/\($0)") }

        #if os(macOS)
            if generatePdfs || (!allCached && PDFExporter.isSupported) {
                let port = 18_427
                let server = Process()
                server.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
                server.arguments = ["-m", "http.server", "\(port)", "--bind", "127.0.0.1", "--directory", output]
                server.standardOutput = FileHandle.nullDevice
                server.standardError = FileHandle.nullDevice
                try server.run()
                defer {
                    server.terminate()
                    server.waitUntilExit()
                }
                Thread.sleep(forTimeInterval: 0.4)

                let base = "http://127.0.0.1:\(port)"
                let jobs: [PDFExportJob] = [
                    PDFExportJob(
                        sourceURL: "\(base)/cv/",
                        outputPath: "\(cacheDir)/cv.pdf",
                        requiredSubstrings: [GCQDData.ownerName, "Maintastic", "Ask"]
                    ),
                    PDFExportJob(
                        sourceURL: "\(base)/cv/ats/",
                        outputPath: "\(cacheDir)/cv-ats.pdf",
                        requiredSubstrings: [GCQDData.ownerName, GCQDData.phone, "Maintastic", "Ask"]
                    ),
                    PDFExportJob(
                        sourceURL: "\(base)/fr/cv/",
                        outputPath: "\(cacheDir)/cv.fr.pdf",
                        requiredSubstrings: [GCQDData.ownerName, "Maintastic", "Ask"]
                    ),
                    PDFExportJob(
                        sourceURL: "\(base)/fr/cv/ats/",
                        outputPath: "\(cacheDir)/cv-ats.fr.pdf",
                        requiredSubstrings: [GCQDData.ownerName, GCQDData.phone, "Maintastic", "Ask"]
                    )
                ]
                let reports = try MainActor.assumeIsolated { try PDFExporter.export(jobs) }
                for rep in reports {
                    let name = URL(fileURLWithPath: rep.outputPath).lastPathComponent
                    print("Generated PDF \(name): \(rep.pageCount) page(s), \(rep.characterCount) chars, \(rep.byteCount) B")
                }
            }
        #else
            if generatePdfs && !allCached {
                FileHandle.standardError.write(Data("PDF generation requires macOS WebKit; using cached .esperluette/pdfs\n".utf8))
            }
        #endif

        for name in pdfNames {
            let src = "\(cacheDir)/\(name)"
            let dst = "\(output)/\(name)"
            guard fm.fileExists(atPath: src) else { continue }
            if fm.fileExists(atPath: dst) { try fm.removeItem(atPath: dst) }
            try fm.copyItem(atPath: src, toPath: dst)
        }
    }

    private func generateOpenGraphImages(output: String, repos: [String: GitHubRepo]) throws {
        let brand = OpenGraphBrand(bold: GCQDData.ownerName, host: "gcqd.fr")
        let ogDir = "\(output)/assets/og"

        var langTotals: [String: Int] = [:]
        for key in GCQDData.nowRepos {
            if let repo = repos[key] {
                for (lang, bytes) in repo.languages { langTotals[lang, default: 0] += bytes }
            }
        }
        let grandTotal = Double(max(1, langTotals.values.reduce(0, +)))
        let segments: [OpenGraphAccentSegment] = langTotals
            .sorted { $0.value > $1.value }
            .compactMap { lang, bytes in
                let share = Double(bytes) / grandTotal
                guard share >= 0.03 else { return nil }
                return OpenGraphAccentSegment(color: GCQDData.languageColors[lang] ?? "#9a9a9a", share: share)
            }

        var specs: [OpenGraphCardSpec] = [
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/home-en.png",
                brand: brand,
                title: "iOS Engineer & Swift Tooling",
                subtitle: "Swift across iOS and macOS, developer tools, static analysis and interface design.",
                footer: "Aachen, Germany · Maintastic · Aemi Studio",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/home-fr.png",
                brand: brand,
                title: "Ingénieur iOS & outils Swift",
                subtitle: "Swift sur iOS et macOS, outils de développement, analyse statique et design d’interface.",
                footer: "Aix-la-Chapelle · Maintastic · Aemi Studio",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/cv-en.png",
                brand: brand,
                eyebrow: "Curriculum Vitae",
                title: CVData.title.en,
                subtitle: CVData.summary.en,
                footer: "Aachen, Germany · PDF, ATS, TXT & JSON Resume",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/cv-fr.png",
                brand: brand,
                eyebrow: "Curriculum Vitae",
                title: CVData.title.fr,
                subtitle: CVData.summary.fr,
                footer: "Aix-la-Chapelle · PDF, ATS, TXT & JSON Resume",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/cv-ats-en.png",
                brand: brand,
                eyebrow: "ATS Resume",
                title: CVData.title.en,
                subtitle: CVData.summary.en,
                footer: "Single-column plain ATS format · gcqd.fr/cv/ats",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/cv-ats-fr.png",
                brand: brand,
                eyebrow: "CV (format ATS)",
                title: CVData.title.fr,
                subtitle: CVData.summary.fr,
                footer: "Format ATS simple colonne · gcqd.fr/fr/cv/ats",
                accentSegments: segments
            ),
            OpenGraphCardSpec(
                outputPath: "\(ogDir)/archive.png",
                brand: brand,
                eyebrow: "Writing",
                title: "Archive",
                subtitle: "Older articles kept at their original URLs, plus earlier web projects.",
                footer: "2018–2024 · gcqd.fr/archive"
            )
        ]

        for post in GCQDData.archivedPosts + GCQDData.archived2019Posts {
            let isFR = post.locale.languageCode == "fr"
            let eyebrow = "\(post.displayDate ?? post.date) · \(isFR ? "Archivé" : "Archived")"
            specs.append(
                OpenGraphCardSpec(
                    outputPath: "\(ogDir)/\(post.ogSlug).png",
                    brand: brand,
                    eyebrow: eyebrow,
                    title: post.title,
                    subtitle: post.description,
                    footer: "gcqd.fr\(post.routePath)"
                )
            )
        }

        try OpenGraphGenerator.generate(specs)
        print("Generated \(specs.count) OpenGraph images -> \(output)/assets/og/")
    }

    /// Cleans Jekyll-only liquid tags (`{% include image-caption.html ... %}`, `{% include video-caption.html ... %}`)
    /// and Kramdown inline attribute lists (`{:target="_blank"}`, `{:target=""}`) so archived `_posts/*.md`
    /// render cleanly through `AemiMarkdown`.
    private func preprocessLegacyJekyll(_ raw: String) -> String {
        var lines: [String] = []
        for line in raw.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("{%") && trimmed.hasSuffix("%}") {
                if let figure = renderLegacyInclude(trimmed) {
                    lines.append(figure)
                }
                continue
            }
            if trimmed.hasPrefix("<div ") || trimmed == "</div>" { continue }
            if trimmed.contains("/assets/images/attached/18/11/29/wordlite_opt.png") {
                lines.append(#"<figure class="article-fig"><a href="https://www.planethoster.com/en/World-Lite" target="_blank" rel="noopener noreferrer"><img src="/assets/images/attached/18/11/29/wordlite_opt.png" alt="PlanetHoster World-Lite" width="1200" height="720" loading="lazy"></a></figure>"#)
                continue
            }
            lines.append(stripKramdownIAL(String(line)))
        }
        return lines.joined(separator: "\n")
    }

    private func stripKramdownIAL(_ line: String) -> String {
        var result = line
        while let start = result.range(of: "{:"),
            let end = result[start.upperBound...].firstIndex(of: "}")
        {
            result.removeSubrange(start.lowerBound ... end)
        }
        return result
    }

    private func renderLegacyInclude(_ tag: String) -> String? {
        guard let name = extractIncludeParam("name", from: tag) else { return nil }
        let explicitCaption = extractIncludeParam("caption", from: tag)
        let explicitAlt = extractIncludeParam("alt", from: tag)
        let alt = explicitAlt ?? explicitCaption ?? ""
        let escapedAlt = escapeHTMLAttr(alt)
        let captionText: String? =
            if tag.contains("-caption.html") {
                explicitCaption ?? explicitAlt
            } else {
                explicitCaption
            }
        let figcaption = captionText.map { "<figcaption>\(escapeHTMLText($0))</figcaption>" } ?? ""

        if tag.contains("video-caption.html") {
            return #"<figure class="article-fig"><video controls muted loop playsinline preload="metadata" aria-label="\#(escapedAlt)"><source src="\#(name).1080p.webm" type="video/webm"><source src="\#(name).1080p.mp4" type="video/mp4"></video>\#(figcaption)</figure>"#
        }
        if tag.contains("image-caption.html") || tag.contains("image.html") {
            return #"<figure class="article-fig"><picture><source srcset="\#(name).avif" type="image/avif"><source srcset="\#(name).webp" type="image/webp"><img src="\#(name).jpg" alt="\#(escapedAlt)" width="1440" height="900" loading="lazy"></picture>\#(figcaption)</figure>"#
        }
        return nil
    }

    private func extractIncludeParam(_ key: String, from tag: String) -> String? {
        let marker = "\(key)=\""
        guard let start = tag.range(of: marker) else { return nil }
        var idx = start.upperBound
        var out = ""
        while idx < tag.endIndex {
            let ch = tag[idx]
            if ch == "\\", tag.index(after: idx) < tag.endIndex {
                idx = tag.index(after: idx)
                out.append(tag[idx])
            } else if ch == "\"" {
                return out
            } else {
                out.append(ch)
            }
            idx = tag.index(after: idx)
        }
        return nil
    }

    private func escapeHTMLAttr(_ raw: String) -> String {
        raw.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    private func escapeHTMLText(_ raw: String) -> String {
        raw.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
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
        let assetsSrc = "\(root)/assets"
        let assetsDst = "\(output)/assets"
        if fm.fileExists(atPath: assetsSrc) {
            try fm.createDirectory(atPath: assetsDst, withIntermediateDirectories: true)
            for item in try fm.contentsOfDirectory(atPath: assetsSrc) {
                let src = "\(assetsSrc)/\(item)"
                let dst = "\(assetsDst)/\(item)"
                if fm.fileExists(atPath: dst) { try fm.removeItem(atPath: dst) }
                try fm.copyItem(atPath: src, toPath: dst)
            }
        }
        for name in ["favicon.ico", ".well-known"] {
            let src = "\(root)/\(name)"
            let dst = "\(output)/\(name)"
            guard fm.fileExists(atPath: src) else { continue }
            if fm.fileExists(atPath: dst) { try fm.removeItem(atPath: dst) }
            try fm.copyItem(atPath: src, toPath: dst)
        }
    }
}
