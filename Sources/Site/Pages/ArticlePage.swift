internal import Esperluette
internal import Foundation

struct ArticlePage: Page {
    static let routePath = "/article"
    let post: ArchivedPostMeta
    let markdownBody: String
    let assetsRoot: String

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
        let isFR = post.locale == "fr"
        let readLabel = L10n.string(.articleReadMinutes(Int64(rendered.readingMinutes)), locale: post.localeIdentifier)
        let parsedDate = SiteContent.shared.parseISODate(post.date)

        SiteShell {
            SiteHeader()
        } content: {
            HTMLFlow.article {
                HTMLFlow.header(classes: .class(ArticleClasses.articleHead)) {
                    HTMLFlow.p(classes: .class(ArticleClasses.articleMeta)) {
                        HTMLPhrasing.time(dateTime: post.date) {
                            if let custom = post.displayDate {
                                custom
                            } else if let parsedDate {
                                Text(parsedDate, format: .dateTime.day().month(.abbreviated).year())
                            } else {
                                post.date
                            }
                        }
                        "\(Typography.separator)\(readLabel)\(Typography.separator)"
                        HTMLPhrasing.span(classes: .class(SiteClasses.tag)) { Text(.badgeArchived) }
                    }
                    HTMLFlow.h1 { post.title }
                    HTMLFlow.p(classes: .class(ArticleClasses.articleLede)) { post.description }
                    if let thumb = post.thumbnailSVG {
                        HTMLFlow.img(
                            src: thumb,
                            alt: .verbatim(post.title),
                            width: 1440,
                            height: 900,
                            classes: .class(ArticleClasses.articleThumb),
                            .fetchPriority(.high)
                        )
                    }
                }
                HTMLFlow.div(classes: .class(SiteClasses.prose)) {
                    HTMLFlow.rawHTML(rendered.html, markdownFallback: markdownBody)
                }
            }
            SiteFooter(alternatePath: isFR ? "/" : "/fr/")
        }
    }
}
