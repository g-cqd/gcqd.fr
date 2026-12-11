internal import Esperluette
internal import Foundation

/// Preloaded archived writing store combining `_posts/` Markdown files with `SiteContent.shared.archivedPosts`.
struct ArchivedPostsStore: SiteStore {
    static var provider: some DataProvider<[ArchivedPostDocument]> {
        DirectoryProvider<(fileName: String, body: String)>(
            directory: .posts,
            fileExtension: "md",
            recursive: true
        ) { fileName, _, data in
            guard let body = String(data: data, encoding: .utf8) else { return nil }
            return (fileName, body)
        }
        .map(cacheTag: "join-meta") { rawFiles in
            let bodyByFile = Dictionary(uniqueKeysWithValues: rawFiles.map { ($0.fileName, $0.body) })
            return SiteContent.shared.archivedPosts.compactMap { meta in
                guard let body = bodyByFile[meta.file] else { return nil }
                return ArchivedPostDocument(meta: meta, markdownBody: body)
            }
        }
    }

    static var defaultValue: [ArchivedPostDocument] { [] }
}
