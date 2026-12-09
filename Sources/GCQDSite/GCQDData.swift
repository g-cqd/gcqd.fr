internal import Esperluette
internal import Foundation

struct LocalizedPair: Sendable, Hashable {
    let en: String
    let fr: String

    func text(_ locale: LocaleIdentifier) -> String {
        locale.languageCode == "fr" ? fr : en
    }
}

struct GitHubRepo: Codable, Sendable, Hashable {
    let owner: String
    let name: String
    let description: String
    let stars: Int
    let pushed: String
    let languages: [String: Int]
    let release: String?
    let weekly_commits: [Int]?
}

struct WorkItem: Sendable, Hashable {
    let org: String
    let role: LocalizedPair
    let start: String
    let end: String?
    let url: LocalizedPair?
}

struct SocialLink: Sendable, Hashable {
    let name: String
    let handle: String
    let url: String
    let rel: [String]
}

struct ArchivedPostMeta: Sendable, Hashable {
    let file: String
    let date: String
    let displayDate: String?
    let title: String
    let description: String
    let routePath: String
    let thumbnailSVG: String?
    let openGraphJPG: String?
    let locale: LocaleIdentifier

    init(
        file: String,
        date: String,
        displayDate: String? = nil,
        title: String,
        description: String,
        routePath: String,
        thumbnailSVG: String? = nil,
        openGraphJPG: String? = nil,
        locale: LocaleIdentifier = .english
    ) {
        self.file = file
        self.date = date
        self.displayDate = displayDate
        self.title = title
        self.description = description
        self.routePath = routePath
        self.thumbnailSVG = thumbnailSVG
        self.openGraphJPG = openGraphJPG
        self.locale = locale
    }

    var ogSlug: String {
        let trimmed = routePath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return "post-\(trimmed.replacingOccurrences(of: "/", with: "-").lowercased())"
    }
}

struct OlderArticle: Sendable, Hashable {
    let title: String
    let year: String
    let url: String
}

struct ArtifactItem: Sendable, Hashable {
    let name: String
    let years: String
    let url: String
}

struct CVEntry: Sendable, Hashable {
    let org: String
    let url: LocalizedPair?
    let role: LocalizedPair
    let kind: LocalizedPair
    let start: String
    let end: String?
    let place: LocalizedPair?
    let points: [LocalizedPair]
}

struct CVEducation: Sendable, Hashable {
    let org: String
    let url: String?
    let degree: LocalizedPair
    let start: String
    let end: String
    let place: LocalizedPair?
    let focus: LocalizedPair?
    let topics: LocalizedPair
}

struct CVNamedItem: Sendable, Hashable {
    let name: String
    let detail: LocalizedPair
    let when: LocalizedPair
    let url: String?
}

enum GCQDData {
    static let ownerName = "Guillaume Coquard"
    static let email = "public@gcqd.fr"
    static let phone = "+33 7 61 37 01 07"

    static let nowRepos = [
        "g-cqd/Ask", "g-cqd/Sunset", "g-cqd/deadwood", "g-cqd/arcleak",
        "g-cqd/swift-search", "g-cqd/AemiHTTP", "g-cqd/AemiJSON", "g-cqd/litmus"
    ]
    static let toolRepos = [
        "g-cqd/deadwood", "g-cqd/arcleak", "g-cqd/dolly", "g-cqd/fcheck",
        "g-cqd/litmus", "g-cqd/swift-search", "g-cqd/AnalyzerKit", "g-cqd/apple-docs"
    ]
    static let packageRepos = [
        "g-cqd/Aemi", "g-cqd/AemiJSON", "g-cqd/AemiHTTP", "g-cqd/AemiRegex",
        "g-cqd/AemiMarkdown", "g-cqd/AemiHTML", "g-cqd/AemiMCP", "g-cqd/AemiProtobuf"
    ]
    static let appRepos = [
        "g-cqd/Ask", "g-cqd/Sunset", "g-cqd/VMRunner", "g-cqd/MacFS", "g-cqd/TerminalKit", "g-cqd/Basalt"
    ]
    static let cvProjects = [
        "g-cqd/Ask", "g-cqd/deadwood", "g-cqd/arcleak", "g-cqd/AemiHTTP", "g-cqd/AemiJSON"
    ]

    static let shortDescriptions: [String: LocalizedPair] = [
        "g-cqd/Ask": LocalizedPair(en: "Coding agent for the terminal, on macOS", fr: "Agent de code pour le terminal, sur macOS"),
        "g-cqd/Sunset": LocalizedPair(en: "Terminal, browser & documents in one Mac workspace", fr: "Terminal, navigateur & documents dans un même espace Mac"),
        "g-cqd/deadwood": LocalizedPair(en: "Dead-code analyzer", fr: "Détection de code mort"),
        "g-cqd/arcleak": LocalizedPair(en: "Retain cycles & memory leaks", fr: "Retain cycles & fuites mémoire"),
        "g-cqd/dolly": LocalizedPair(en: "Duplicate-code detector", fr: "Détection de code dupliqué"),
        "g-cqd/fcheck": LocalizedPair(en: "Concurrency & reentrancy checks", fr: "Vérification de la concurrence & de la réentrance"),
        "g-cqd/litmus": LocalizedPair(en: "Mutation testing", fr: "Mutation testing"),
        "g-cqd/swift-search": LocalizedPair(en: "Symbol search over LSP & MCP", fr: "Recherche de symboles via LSP & MCP"),
        "g-cqd/AnalyzerKit": LocalizedPair(en: "Shared core of the analyzers", fr: "Socle commun des analyseurs"),
        "g-cqd/apple-docs": LocalizedPair(en: "Apple documentation, offline", fr: "La documentation Apple, hors ligne"),
        "g-cqd/Aemi": LocalizedPair(en: "Foundation: SIMD kernels, I/O, runtime", fr: "Socle\u{202F}: kernels SIMD, I/O, runtime"),
        "g-cqd/AemiJSON": LocalizedPair(en: "SIMD JSON, JSON5, Schema, JSON-RPC", fr: "JSON SIMD, JSON5, Schema, JSON-RPC"),
        "g-cqd/AemiHTTP": LocalizedPair(en: "HTTP/1.1, 2 & 3 without SwiftNIO", fr: "HTTP/1.1, 2 & 3 sans SwiftNIO"),
        "g-cqd/AemiRegex": LocalizedPair(en: "Linear-time RE2 engine", fr: "Moteur RE2 en temps linéaire"),
        "g-cqd/AemiMarkdown": LocalizedPair(en: "Streaming CommonMark & GFM", fr: "CommonMark & GFM en streaming"),
        "g-cqd/AemiHTML": LocalizedPair(en: "WHATWG HTML5 parser", fr: "Parser HTML5 conforme WHATWG"),
        "g-cqd/AemiMCP": LocalizedPair(en: "Model Context Protocol", fr: "Model Context Protocol"),
        "g-cqd/AemiProtobuf": LocalizedPair(en: "Protocol Buffers without Foundation", fr: "Protocol Buffers sans Foundation"),
        "g-cqd/VMRunner": LocalizedPair(en: "Virtual machines on Apple silicon", fr: "Machines virtuelles sur Apple silicon"),
        "g-cqd/MacFS": LocalizedPair(en: "Btrfs, NTFS, ext4 & XFS on macOS", fr: "Btrfs, NTFS, ext4 & XFS sur macOS"),
        "g-cqd/TerminalKit": LocalizedPair(en: "Terminal I/O & rendering", fr: "I/O & rendu pour le terminal"),
        "g-cqd/Basalt": LocalizedPair(en: "Local LLM inference on Apple silicon", fr: "Inférence LLM en local sur Apple silicon")
    ]

    static let languageColors: [String: String] = [
        "Swift": "#F05138", "C": "#555555", "C++": "#f34b7d", "Objective-C": "#438eff",
        "Shell": "#89e051", "Python": "#3572A5", "JavaScript": "#f1e05a", "TypeScript": "#3178c6",
        "Go": "#00ADD8", "Rust": "#dea584", "HTML": "#e34c26", "CSS": "#663399", "Metal": "#8f14e9"
    ]

    static let socials: [SocialLink] = [
        SocialLink(name: "GitHub", handle: "@g-cqd", url: "https://github.com/g-cqd", rel: []),
        SocialLink(name: "LinkedIn", handle: "in/gcqd", url: "https://www.linkedin.com/in/gcqd", rel: []),
        SocialLink(name: "Bluesky", handle: "@gcqd.fr", url: "https://bsky.app/profile/gcqd.fr", rel: []),
        SocialLink(name: "Mastodon", handle: "@gcqd@mastodon.social", url: "https://mastodon.social/@gcqd", rel: ["me"]),
        SocialLink(name: "Threads", handle: "@g.cqd", url: "https://www.threads.net/@g.cqd", rel: []),
        SocialLink(name: "X", handle: "@gcqd_", url: "https://x.com/gcqd_", rel: []),
        SocialLink(name: "Instagram", handle: "@g.cqd", url: "https://www.instagram.com/g.cqd", rel: []),
        SocialLink(name: "Email", handle: email, url: "mailto:\(email)", rel: [])
    ]

    static let workSummary: [WorkItem] = [
        WorkItem(org: "Maintastic", role: LocalizedPair(en: "iOS engineer & technical coordinator", fr: "Ingénieur iOS & coordinateur technique"), start: "2025", end: nil, url: LocalizedPair(en: "https://www.maintastic.com/", fr: "https://www.maintastic.com/")),
        WorkItem(org: "Aemi Studio", role: LocalizedPair(en: "Side project, non-profit", fr: "Side project, sans but lucratif"), start: "2024", end: nil, url: LocalizedPair(en: "https://aemi.studio", fr: "https://aemi.studio/fr/")),
        WorkItem(org: "Apple Developer Academy", role: LocalizedPair(en: "Naples", fr: "Naples"), start: "2023", end: "2024", url: LocalizedPair(en: "https://developeracademy.unina.it", fr: "https://developeracademy.unina.it")),
        WorkItem(org: "SERMA Safety & Security", role: LocalizedPair(en: "Web & mobile pentester", fr: "Pentester web & mobile"), start: "2021", end: "2023", url: LocalizedPair(en: "https://www.serma-safety-security.com/en/", fr: "https://www.serma-safety-security.com/")),
        WorkItem(org: "XWiki", role: LocalizedPair(en: "Web developer, security", fr: "Développeur web, sécurité"), start: "2021", end: "2021", url: LocalizedPair(en: "https://xwiki.com/en/", fr: "https://xwiki.com/fr/"))
    ]

    static let archivedPosts: [ArchivedPostMeta] = [
        ArchivedPostMeta(file: "2024-04-10-suibridge-an-interface-between-swiftui-and-uikit.md", date: "2024-04-10", title: "SUIBridge, an interface between SwiftUI & UIKit", description: "SUIBridge is a Swift Package aimed to close the gap between SwiftUI and UIKit paradigms.", routePath: "/24/04/10/suibridge-an-interface-between-swiftui-and-uikit", thumbnailSVG: "/assets/images/thumbnails/24/04/10/suibridge-an-interface-between-swiftui-and-uikit.svg", openGraphJPG: "/assets/images/thumbnails/24/04/10/suibridge-an-interface-between-swiftui-and-uikit.opengraph.jpg"),
        ArchivedPostMeta(file: "2022-07-04-Wireguard-full-power-with-warp-and-nextdns.md", date: "2022-07-04", title: "WireGuard, full power with Cloudflare WARP and NextDNS", description: "How to gain full control and complete privacy over your internet traffic with WireGuard, WARP and NextDNS.", routePath: "/22/07/04/Wireguard-full-power-with-warp-and-nextdns", thumbnailSVG: "/assets/images/thumbnails/22/07/04/wireguard-full-power-with-warp-and-nextdns.svg", openGraphJPG: "/assets/images/thumbnails/22/07/04/wireguard-full-power-with-warp-and-nextdns.opengraph.jpg"),
        ArchivedPostMeta(file: "2022-06-20-yet-another-way-to-enumerate-wordpress-users-through-login-page.md", date: "2022-06-20", title: "Yet Another Way to Enumerate WordPress Users through Login Page", description: "A technique to enumerate WordPress users through the login page.", routePath: "/22/06/20/yet-another-way-to-enumerate-wordpress-users-through-login-page", thumbnailSVG: "/assets/images/thumbnails/22/06/20/yet-another-way-to-enumerate-wordpress-users-through-login-page.svg", openGraphJPG: "/assets/images/thumbnails/22/06/20/yet-another-way-to-enumerate-wordpress-users-through-login-page.opengraph.jpg"),
        ArchivedPostMeta(file: "2021-05-20-aemijs-vanilla-independent-but-powerful.md", date: "2021-05-20", title: "aemiJS, vanilla, independent but powerful", description: "A full-featured set of vanilla JavaScript libraries for web development.", routePath: "/21/05/20/aemijs-vanilla-independent-but-powerful", thumbnailSVG: "/assets/images/thumbnails/21/05/20/aemijs-vanilla-independent-but-powerful.svg", openGraphJPG: "/assets/images/thumbnails/21/05/20/aemijs-vanilla-independent-but-powerful.opengraph.jpg"),
        ArchivedPostMeta(file: "2021-05-19-install-wordpress-with-xampp-on-macos.md", date: "2021-05-19", title: "Install WordPress with XAMPP on macOS", description: "A guided tutorial to install WordPress on macOS with XAMPP.", routePath: "/21/05/19/install-wordpress-with-xampp-on-macos", thumbnailSVG: "/assets/images/thumbnails/21/05/19/install-wordpress-with-xampp-on-macos.svg", openGraphJPG: "/assets/images/thumbnails/21/05/19/install-wordpress-with-xampp-on-macos.opengraph.jpg"),
        ArchivedPostMeta(file: "2018-11-29-free-web-hosting.md", date: "2018-11-29", title: "Free Web Hosting", description: "A tutorial to host your first website for free.", routePath: "/18/11/29/free-web-hosting", thumbnailSVG: "/assets/images/thumbnails/18/11/29/free-web-hosting.svg", openGraphJPG: "/assets/images/thumbnails/18/11/29/free-web-hosting.opengraph.jpg"),
        ArchivedPostMeta(file: "2018-11-29-virtual-hosts-with-xampp.md", date: "2018-11-29", title: "Virtual Hosts with XAMPP", description: "A tutorial to configure virtual hosts with XAMPP on macOS.", routePath: "/18/11/29/virtual-hosts-with-xampp", thumbnailSVG: "/assets/images/thumbnails/18/11/29/virtual-hosts-with-xampp.svg", openGraphJPG: "/assets/images/thumbnails/18/11/29/virtual-hosts-with-xampp.opengraph.jpg"),
        ArchivedPostMeta(file: "2018-11-29-first-database-with-xampp.md", date: "2018-11-29", title: "First Database with XAMPP", description: "A tutorial to set up a MySQL database with XAMPP on macOS.", routePath: "/18/11/29/first-database-with-xampp", thumbnailSVG: "/assets/images/thumbnails/18/11/29/first-database-with-xampp.svg", openGraphJPG: "/assets/images/thumbnails/18/11/29/first-database-with-xampp.opengraph.jpg")
    ]

    static let olderArticles: [OlderArticle] = [
        OlderArticle(title: "Les bases", year: "2019", url: "/19/basics"),
        OlderArticle(title: "Apprendre à coder", year: "2019", url: "/19/learn-to-code"),
        OlderArticle(title: "Bêta", year: "2019", url: "/19/beta"),
        OlderArticle(title: "Typographie", year: "2019", url: "/19/typography"),
        OlderArticle(title: "Summer Works", year: "2019", url: "/19/summer-works")
    ]

    static let archived2019Posts: [ArchivedPostMeta] = [
        ArchivedPostMeta(file: "archive-2019/basics.md", date: "2019-01-05", displayDate: "2019", title: "Les bases", description: "Les basiques de l’apprentissage de la programmation en autonomie.", routePath: "/19/basics", locale: .french),
        ArchivedPostMeta(file: "archive-2019/learn-to-code.md", date: "2019-01-04", displayDate: "2019", title: "Apprendre à coder", description: "Deux plateformes pour apprendre ou approfondir les technologies de l’information depuis chez soi.", routePath: "/19/learn-to-code", locale: .french),
        ArchivedPostMeta(file: "archive-2019/beta.md", date: "2019-01-03", displayDate: "2019", title: "Bêta", description: "Retour d’expérience sur une année en tant que bêta-testeur public sur iOS.", routePath: "/19/beta", locale: .french),
        ArchivedPostMeta(file: "archive-2019/typography.md", date: "2019-01-02", displayDate: "2019", title: "Typographie", description: "Réflexions sur le web design, l’expérience utilisateur et la typographie.", routePath: "/19/typography", locale: .french),
        ArchivedPostMeta(file: "archive-2019/summer-works.md", date: "2019-01-01", displayDate: "2019", title: "Summer Works", description: "Nouveau thème WordPress minimaliste aemi et travaux d’été.", routePath: "/19/summer-works", locale: .french)
    ]

    static func personJSONLD(locale: LocaleIdentifier) -> String {
        let jobTitle = CVData.title.text(locale)
        let city = locale.languageCode == "fr" ? "Aix-la-Chapelle" : "Aachen"
        return """
        {"@context":"https://schema.org","@type":"Person","name":"\(ownerName)","jobTitle":"\(jobTitle)","url":"https://gcqd.fr","email":"mailto:\(email)","address":{"@type":"PostalAddress","addressLocality":"\(city)","addressCountry":"DE"},"worksFor":{"@type":"Organization","name":"Maintastic","url":"https://www.maintastic.com/"},"sameAs":["https://github.com/g-cqd","https://www.linkedin.com/in/gcqd","https://bsky.app/profile/gcqd.fr","https://mastodon.social/@gcqd","https://aemi.studio"]}
        """
    }

    static func articleJSONLD(_ post: ArchivedPostMeta) -> String {
        let escapedTitle = post.title.replacingOccurrences(of: "\"", with: "\\\"")
        let escapedDesc = post.description.replacingOccurrences(of: "\"", with: "\\\"")
        return """
        {"@context":"https://schema.org","@type":"BlogPosting","headline":"\(escapedTitle)","description":"\(escapedDesc)","datePublished":"\(post.date)","inLanguage":"\(post.locale.code)","url":"https://gcqd.fr\(post.routePath)","author":{"@type":"Person","name":"\(ownerName)","url":"https://gcqd.fr"}}
        """
    }

    static let artifacts: [ArtifactItem] = [
        ArtifactItem(name: "Aemi WordPress theme", years: "2018–2021", url: "https://github.com/g-cqd/aemi-wp"),
        ArtifactItem(name: "aemi-jekyll-theme", years: "2022–2026", url: "https://github.com/g-cqd/aemi-jekyll-theme"),
        ArtifactItem(name: "aemiJS", years: "2020", url: "https://github.com/g-cqd/aemijs"),
        ArtifactItem(name: "aemi-lightbox", years: "2019", url: "https://github.com/g-cqd/aemi-lightbox"),
        ArtifactItem(name: "Taquin (A* puzzle)", years: "2019–2021", url: "https://g-cqd.github.io/Taquin"),
        ArtifactItem(name: "Sudoku", years: "2020", url: "https://g-cqd.github.io/Sudoku")
    ]
}
