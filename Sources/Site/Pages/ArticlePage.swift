internal import Esperluette
internal import Foundation

@Page(parent: ArchivePage.self, section: .archive)
struct ArticlePage: DynamicPage {
    @Environment(\.rootDirectory) private var assetsRoot
    let document: ArchivedPostDocument

    private var post: ArchivedPostMeta { document.meta }
    private var markdownBody: String { document.markdownBody }

    var route: ArchivedPostMeta { post }
    var pageLocale: LocaleIdentifier? { post.localeIdentifier }
    var lastModified: String? { post.date }

    var metadata: PageMetadata {
        let site = SiteContent.shared
        let posting = SchemaBlogPosting(
            headline: post.title,
            description: post.description,
            datePublished: post.date,
            inLanguage: post.locale,
            url: "https://gcqd.fr\(post.routePath)",
            author: .person(name: site.ownerName, url: "https://gcqd.fr")
        )
        return PageMetadata(
            title: "\(post.title) · \(site.ownerName)",
            description: post.description,
            openGraphType: "article",
            openGraphImage: "https://gcqd.fr/assets/og/\(post.ogSlug).png",
            jsonLD: [JSONLDEncoder.encode(posting)]
        )
    }

    var body: some View {
        let rendered = MarkdownHTMLRenderer.render(markdownBody, siteHost: "gcqd.fr", assetsRoot: assetsRoot)
        let readLabel = L10n.string(.articleReadMinutes(Int64(rendered.readingMinutes)), locale: post.localeIdentifier)
        let parsedDate = SiteContent.shared.parseISODate(post.date)

        SiteShell {
            SiteHeader()
        } content: {
            article {
                header {
                    p {
                        time(datetime: post.date) {
                            if let custom = post.displayDate {
                                custom
                            } else if let parsedDate {
                                Text(parsedDate, format: .dateTime.day().month(.abbreviated).year())
                            } else {
                                post.date
                            }
                        }
                        "\(Typography.separator)\(readLabel)\(Typography.separator)"
                        span { Text(.badgeArchived) }.class(SiteClasses.tag)
                    }
                    .class(ArticleClasses.articleMeta)
                    h1 { post.title }
                    p { post.description }.class(ArticleClasses.articleLede)
                    if let thumb = post.thumbnailSVG {
                        img(src: thumb, alt: .verbatim(post.title), width: 1440, height: 900, .fetchPriority(.high))
                            .class(ArticleClasses.articleThumb)
                    }
                }
                .class(ArticleClasses.articleHead)
                div {
                    rawHTML(rendered.html, markdownFallback: markdownBody)
                }
                .class(SiteClasses.prose)
            }
            SiteFooter()
        }
    }
}
