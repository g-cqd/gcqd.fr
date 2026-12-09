internal import Esperluette
internal import EsperluetteTheme

struct GCQDCVPage: Page {
    static let routePath = "/cv"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]
    let atsMode: Bool

    var metadata: PageMetadata {
        PageMetadata(
            title: atsMode ? "CV (ATS) · \(GCQDData.ownerName)" : "CV · \(GCQDData.ownerName)",
            description: CVData.summary.text(locale)
        )
    }

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let altPath: String =
            if atsMode { isFR ? "/cv/ats" : "/fr/cv/ats" } else { isFR ? "/cv" : "/fr/cv" }
        let togglePath: String =
            if atsMode { isFR ? "/fr/cv" : "/cv" } else { isFR ? "/fr/cv/ats" : "/cv/ats" }
        let txtPath = isFR ? "/cv.fr.txt" : "/cv.txt"
        let jsonPath = isFR ? "/cv.fr.json" : "/cv.json"

        PageShell {
            GCQDHeader(alternatePath: altPath)
        } content: {
            Element("header", classes: [GCQDStyles.cvHead]) {
                Heading(1, GCQDData.ownerName)
                Element("p", classes: [GCQDStyles.cvTitle]) {
                    Text("\(CVData.title.text(locale)) · \(CVData.location.text(locale))")
                }
                Paragraph(CVData.summary.text(locale))
                Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.cvContact]) {
                    Element("li") { Link(GCQDData.email, href: "mailto:\(GCQDData.email)") }
                    Element("li") {
                        if atsMode {
                            Text(GCQDData.phone)
                        } else {
                            ObfuscatedText(GCQDData.phone, ariaLabel: isFR ? "Téléphone" : "Phone")
                        }
                    }
                    Element("li") { Link("gcqd.fr", href: "/") }
                    Element("li") { Link("github.com/g-cqd", href: "https://github.com/g-cqd") }
                    Element("li") { Link("linkedin.com/in/gcqd", href: "https://www.linkedin.com/in/gcqd") }
                    Element("li") { Link("aemi.studio", href: "https://aemi.studio") }
                }
                Element("p", classes: [GCQDStyles.downloads]) {
                    Link(href: togglePath) { LocalizedText(atsMode ? .cvDesigned : .cvAts) }
                    Link(href: txtPath) { LocalizedText(.cvTxt) }
                    Link(href: jsonPath) { LocalizedText(.cvJson) }
                }
            }

            LedgerSection(id: "experience", title: isFR ? "Expérience" : "Experience") {
                Element("ul", attributes: [("role", "list")]) {
                    ForEach(CVData.experience) { exp in
                        Element("li", classes: [GCQDStyles.entry]) {
                            Element("p", classes: [GCQDStyles.entryLine]) {
                                if let url = exp.url?.text(locale) {
                                    Link(exp.org, href: url, classes: [GCQDStyles.entryOrg])
                                } else {
                                    Element("span", classes: [GCQDStyles.entryOrg]) { Text(exp.org) }
                                }
                                Element("span", classes: [GCQDStyles.entryWhen]) {
                                    Text(formatCVSpan(exp.start, exp.end, isFR: isFR, ats: atsMode))
                                }
                            }
                            Paragraph(exp.role.text(locale))
                            Element("p", classes: [GCQDStyles.entryMeta]) {
                                let meta = [exp.kind.text(locale), exp.place?.text(locale)].compactMap(\.self).joined(separator: " · ")
                                Text(meta)
                            }
                            Element("ul", classes: [GCQDStyles.entryPoints]) {
                                ForEach(exp.points) { pt in Element("li") { Text(pt.text(locale)) } }
                            }
                        }
                    }
                }
            }

            LedgerSection(id: "education", title: isFR ? "Formation" : "Education") {
                Element("ul", attributes: [("role", "list")]) {
                    ForEach(CVData.education) { edu in
                        Element("li", classes: [GCQDStyles.entry]) {
                            Element("p", classes: [GCQDStyles.entryLine]) {
                                if let url = edu.url {
                                    Link(edu.org, href: url, classes: [GCQDStyles.entryOrg])
                                } else {
                                    Element("span", classes: [GCQDStyles.entryOrg]) { Text(edu.org) }
                                }
                                Element("span", classes: [GCQDStyles.entryWhen]) {
                                    Text(formatCVSpan(edu.start, edu.end, isFR: isFR, ats: atsMode))
                                }
                            }
                            Paragraph(edu.degree.text(locale))
                            if let place = edu.place {
                                Element("p", classes: [GCQDStyles.entryMeta]) { Text(place.text(locale)) }
                            }
                            if let focus = edu.focus {
                                Element("p", classes: [GCQDStyles.entryFocus]) { Text(focus.text(locale)) }
                            }
                            Element("p", classes: [GCQDStyles.entryTopics]) { Text(edu.topics.text(locale)) }
                        }
                    }
                }
            }

            LedgerSection(id: "skills", title: isFR ? "Compétences" : "Skills") {
                Element("ul", attributes: [("role", "list")]) {
                    ForEach(CVData.skills.indices) { idx in
                        let (k, v) = CVData.skills[idx]
                        Element("li", classes: [GCQDStyles.named]) {
                            Element("span") {
                                Element("span", classes: [GCQDStyles.keyWord]) { Text(k.text(locale)) }
                                Text(" ")
                                Element("span", classes: [GCQDStyles.valWord]) { Text(v.text(locale)) }
                            }
                        }
                    }
                }
            }

            namedLedger(id: "awards", title: isFR ? "Prix & certifications" : "Awards & certifications", items: CVData.awards)
            namedLedger(id: "involvement", title: isFR ? "Engagements" : "Involvement", items: CVData.involvement)

            LedgerSection(id: "languages", title: isFR ? "Langues" : "Languages") {
                Element("ul", attributes: [("role", "list")]) {
                    ForEach(CVData.languages.indices) { idx in
                        let (k, v) = CVData.languages[idx]
                        Element("li", classes: [GCQDStyles.named]) {
                            Element("span") {
                                Element("span", classes: [GCQDStyles.keyWord]) { Text(k.text(locale)) }
                                Text(" ")
                                Element("span", classes: [GCQDStyles.valWord]) { Text(v.text(locale)) }
                            }
                        }
                    }
                }
            }

            LedgerSection(id: "interests", title: isFR ? "Centres d’intérêt" : "Interests") {
                Element("p", classes: [GCQDStyles.entryTopics]) { Text(CVData.interests.text(locale)) }
            }
        }
    }

    private func namedLedger(id: String, title: String, items: [CVNamedItem]) -> some View {
        LedgerSection(id: id, title: title) {
            Element("ul", attributes: [("role", "list")]) {
                ForEach(items) { item in
                    Element("li", classes: [GCQDStyles.named]) {
                        Element("span") {
                            if let url = item.url {
                                Link(item.name, href: url, classes: [GCQDStyles.keyWord])
                            } else {
                                Element("span", classes: [GCQDStyles.keyWord]) { Text(item.name) }
                            }
                            Text(" ")
                            Element("span", classes: [GCQDStyles.valWord]) { Text(item.detail.text(locale)) }
                        }
                        Element("span", classes: [GCQDStyles.entryWhen]) { Text(item.when.text(locale)) }
                    }
                }
            }
        }
    }

    private func formatCVSpan(_ start: String, _ end: String?, isFR: Bool, ats: Bool) -> String {
        let s = ats ? start : String(start.prefix(4))
        guard let end else {
            if ats { return "\(s) - \(isFR ? "aujourd’hui" : "Present")" }
            return isFR ? "Depuis \(s)" : "Since \(s)"
        }
        let e = ats ? end : String(end.prefix(4))
        return s == e ? s : (ats ? "\(s) - \(e)" : "\(s)–\(e)")
    }
}

struct GCQDArchivePage: Page {
    static let routePath = "/archive"

    var metadata: PageMetadata {
        PageMetadata(title: "Archive · \(GCQDData.ownerName)", description: "Archived writing and software artifacts.")
    }

    var body: some View {
        let years = Array(Set(GCQDData.archivedPosts.map { String($0.date.prefix(4)) } + GCQDData.olderArticles.map(\.year)))
            .sorted(by: >)

        PageShell {
            GCQDHeader(alternatePath: "/fr/")
        } content: {
            Heading(1, "Archive")
            Element("p", classes: [GCQDStyles.lede]) { LocalizedText(.archiveIntro) }

            ForEach(years) { year in
                let posts = GCQDData.archivedPosts.filter { $0.date.hasPrefix(year) }
                let older = GCQDData.olderArticles.filter { $0.year == year }
                LedgerSection(id: "y\(year)", title: year) {
                    Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                        ForEach(posts) { post in
                            Element("li", classes: [GCQDStyles.row]) {
                                Link(post.title, href: post.routePath)
                                Element("span", classes: [GCQDStyles.rowDesc])
                                Element("span", classes: [GCQDStyles.rowMeta]) { Text(String(post.date.dropFirst(5))) }
                            }
                        }
                        ForEach(older) { item in
                            Element("li", classes: [GCQDStyles.row]) {
                                Link(item.title, href: item.url)
                                Element("span", classes: [GCQDStyles.rowDesc])
                                Element("span", classes: [GCQDStyles.rowMeta]) {
                                    Element("span", classes: [GCQDStyles.tag]) { Text("FR") }
                                }
                            }
                        }
                    }
                }
            }

            LedgerSection(id: "artifacts", title: "Artifacts") {
                Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                    ForEach(GCQDData.artifacts) { item in
                        Element("li", classes: [GCQDStyles.row]) {
                            Link(item.name, href: item.url)
                            Element("span", classes: [GCQDStyles.rowDesc])
                            Element("span", classes: [GCQDStyles.rowMeta]) { Text(item.years) }
                        }
                    }
                }
            }
        }
    }
}

struct GCQDArticlePage: Page {
    static let routePath = "/article"
    let post: ArchivedPostMeta
    let markdownBody: String

    var metadata: PageMetadata {
        PageMetadata(
            title: "\(post.title) · \(GCQDData.ownerName)",
            description: post.description,
            openGraphType: "article",
            openGraphImage: "https://gcqd.fr\(post.openGraphJPG)"
        )
    }

    var body: some View {
        let rendered = MarkdownHTMLRenderer.render(markdownBody, siteHost: "gcqd.fr")
        PageShell {
            GCQDHeader(alternatePath: "/fr/")
        } content: {
            Element("article") {
                Element("header", classes: [GCQDStyles.articleHead]) {
                    Element("p", classes: [GCQDStyles.articleMeta]) {
                        Element("time", attributes: [("datetime", post.date)]) { Text(post.date) }
                        Text("· \(rendered.readingMinutes) min read ·")
                        Element("span", classes: [GCQDStyles.tag]) { Text("Archived") }
                    }
                    Heading(1, post.title)
                    Paragraph(post.description)
                    Element("aside", classes: [GCQDStyles.archivedNote]) {
                        Text("This article is archived and kept as published on \(post.date). APIs and instructions may have changed since.")
                    }
                    Element("img", attributes: [
                        ("src", post.thumbnailSVG), ("alt", post.title),
                        ("width", "1440"), ("height", "900"), ("fetchpriority", "high")
                    ], classes: [GCQDStyles.articleThumb])
                }
                Element("div", classes: [GCQDStyles.prose]) {
                    RawHTML(rendered.html, markdownFallback: markdownBody)
                }
                Element("p", classes: [GCQDStyles.sectionNote]) {
                    Link(href: "/archive") {
                        Text("Back to archive")
                        Symbol("arrow.right")
                    }
                }
            }
        }
    }
}

struct GCQDNotFoundPage: Page {
    static let routePath = "/404.html"

    var metadata: PageMetadata {
        PageMetadata(title: "404 · \(GCQDData.ownerName)", description: "Page not found.")
    }

    var body: some View {
        PageShell {
            GCQDHeader(alternatePath: "/fr/")
        } content: {
            Heading(1, "404")
            Element("p", classes: [GCQDStyles.lede]) {
                Text("This page could not be found.")
            }
            Element("p", classes: [GCQDStyles.sectionNote]) {
                Link(href: "/") {
                    Text("Back to home")
                    Symbol("arrow.right")
                }
            }
        }
    }
}
