/// Archived post metadata paired with its Markdown body loaded from `_posts/`.
struct ArchivedPostDocument: Sendable, Hashable {
    let meta: ArchivedPostMeta
    let markdownBody: String
}
