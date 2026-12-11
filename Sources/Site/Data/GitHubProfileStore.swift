internal import Esperluette

/// Preloaded GitHub profile summary store backed by `_data/github-profile.json`.
struct GitHubProfileStore: SiteStore {
    static var provider: some DataProvider<GitHubProfile?> {
        FileProvider<GitHubProfile>.dataJSON("github-profile.json")
            .map(cacheTag: "optional") { Optional($0) }
    }

    static var defaultValue: GitHubProfile? { nil }
}
