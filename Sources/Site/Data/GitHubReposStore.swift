internal import Esperluette

/// Preloaded GitHub repository snapshot store backed by `_data/github.json`.
struct GitHubReposStore: SiteStore {
    static var provider: some DataProvider<[String: GitHubRepo]> {
        FileProvider<[String: GitHubRepo]>.dataJSON("github.json")
    }

    static var defaultValue: [String: GitHubRepo] { [:] }
}
