internal import Esperluette

/// Central typed registry of site host, generated artifact paths, and OpenGraph image paths.
enum SiteURLs {
    static let host = "gcqd.fr"
    static let apiProjectsPath = "/api/projects.json"
    static let indexNowPath = "/\(ProjectCatalogExports.indexNowKey).txt"

    static func cvArtifactPath(stem: String, ext: String, locale: LocaleIdentifier) -> String {
        let suffix = locale.languageCode == "fr" ? ".fr" : ""
        return "/\(stem)\(suffix).\(ext)"
    }

    static var cvTextAndJSONPaths: [String] {
        ["txt", "json"]
            .flatMap { ext in
                [LocaleIdentifier.english, .french].map { cvArtifactPath(stem: "cv", ext: ext, locale: $0) }
            }
    }

    static func openGraphImage(_ slug: String, locale: LocaleIdentifier? = nil) -> String {
        if let locale {
            let lang = locale.languageCode == "fr" ? "fr" : "en"
            return "/assets/og/\(slug)-\(lang).png"
        }
        return "/assets/og/\(slug).png"
    }
}
