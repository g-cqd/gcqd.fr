internal import Esperluette
internal import EsperluetteTheme

struct GCQDCVPage: Page {
    static let routePath = "/cv"
    let locale: LocaleIdentifier
    let repos: [String: GitHubRepo]
    let atsMode: Bool

    var metadata: PageMetadata {
        let lang = locale.languageCode == "fr" ? "fr" : "en"
        let ogName = atsMode ? "cv-ats-\(lang)" : "cv-\(lang)"
        return PageMetadata(
            title: atsMode ? "CV (ATS) · \(GCQDData.ownerName)" : "CV · \(GCQDData.ownerName)",
            description: CVData.summary.text(locale),
            openGraphImage: "https://gcqd.fr/assets/og/\(ogName).png",
            jsonLD: [GCQDData.personJSONLD(locale: locale)]
        )
    }

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let altPath: String =
            if atsMode { isFR ? "/cv/ats" : "/fr/cv/ats" } else { isFR ? "/cv" : "/fr/cv" }
        let togglePath: String =
            if atsMode { isFR ? "/fr/cv" : "/cv" } else { isFR ? "/fr/cv/ats" : "/cv/ats" }
        let pdfPath = isFR ? "/cv.fr.pdf" : "/cv.pdf"
        let atsPdfPath = isFR ? "/cv-ats.fr.pdf" : "/cv-ats.pdf"
        let txtPath = isFR ? "/cv.fr.txt" : "/cv.txt"
        let jsonPath = isFR ? "/cv.fr.json" : "/cv.json"

        PageShell {
            GCQDHeader(alternatePath: altPath)
        } content: {
            if atsMode {
                atsBody(
                    isFR: isFR,
                    togglePath: togglePath,
                    pdfPath: pdfPath,
                    atsPdfPath: atsPdfPath,
                    txtPath: txtPath,
                    jsonPath: jsonPath
                )
            } else {
                designedBody(
                    isFR: isFR,
                    togglePath: togglePath,
                    pdfPath: pdfPath,
                    atsPdfPath: atsPdfPath,
                    txtPath: txtPath,
                    jsonPath: jsonPath
                )
            }
        }
    }

    @ViewBuilder
    private func designedBody(
        isFR: Bool,
        togglePath: String,
        pdfPath: String,
        atsPdfPath: String,
        txtPath: String,
        jsonPath: String
    ) -> some View {
        Element("header", classes: [GCQDStyles.cvHead]) {
            Heading(1, GCQDData.ownerName)
            Element("p", classes: [GCQDStyles.cvTitle]) {
                Text("\(CVData.title.text(locale)) · \(CVData.location.text(locale))")
            }
            Paragraph(CVData.summary.text(locale))
            Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.cvContact]) {
                Element("li") { Link(GCQDData.email, href: "mailto:\(GCQDData.email)") }
                Element("li") { ObfuscatedText(GCQDData.phone, ariaLabel: isFR ? "Téléphone" : "Phone") }
                Element("li") { Link("gcqd.fr", href: "/") }
                Element("li") { Link("github.com/g-cqd", href: "https://github.com/g-cqd") }
                Element("li") { Link("linkedin.com/in/gcqd", href: "https://www.linkedin.com/in/gcqd") }
                Element("li") { Link("aemi.studio", href: "https://aemi.studio") }
            }
            downloadsBar(togglePath: togglePath, pdfPath: pdfPath, atsPdfPath: atsPdfPath, txtPath: txtPath, jsonPath: jsonPath)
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
                                Text(formatCVSpan(exp.start, exp.end, isFR: isFR, ats: false))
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
                                Text(formatCVSpan(edu.start, edu.end, isFR: isFR, ats: false))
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

        LedgerSection(id: "oss", title: "Open source") {
            Element("ul", attributes: [("role", "list")]) {
                ForEach(GCQDData.cvProjects) { key in
                    if let repo = repos[key] {
                        Element("li", classes: [GCQDStyles.named]) {
                            Element("span") {
                                Link(repo.name, href: "https://github.com/\(repo.owner)/\(repo.name)", classes: [GCQDStyles.keyWord])
                                Text(" ")
                                Element("span", classes: [GCQDStyles.valWord]) {
                                    Text(GCQDData.shortDescriptions[key]?.text(locale) ?? repo.description)
                                }
                            }
                            if let rel = repo.release {
                                Element("span", classes: [GCQDStyles.entryWhen, GCQDStyles.mono]) { Text(rel) }
                            }
                        }
                    }
                }
            }
        }

        LedgerSection(id: "awards", title: isFR ? "Prix & certifications" : "Awards & certifications") {
            Element("ul", attributes: [("role", "list")]) {
                ForEach(CVData.awards) { item in
                    Element("li", classes: [GCQDStyles.named]) {
                        Element("span") {
                            Element("span", classes: [GCQDStyles.keyWord]) { Text(item.name) }
                            Text(" ")
                            Element("span", classes: [GCQDStyles.valWord]) { Text(item.detail.text(locale)) }
                        }
                        Element("span", classes: [GCQDStyles.entryWhen]) { Text(item.when.text(locale)) }
                    }
                }
            }
        }

        LedgerSection(id: "involvement", title: isFR ? "Engagements" : "Involvement") {
            Element("ul", attributes: [("role", "list")]) {
                ForEach(CVData.involvement) { item in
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
            Paragraph(CVData.interests.text(locale))
        }
    }

    @ViewBuilder
    private func atsBody(
        isFR: Bool,
        togglePath: String,
        pdfPath: String,
        atsPdfPath: String,
        txtPath: String,
        jsonPath: String
    ) -> some View {
        Element("div", classes: [GCQDStyles.ats]) {
            Heading(1, GCQDData.ownerName)
            Element("p", classes: [GCQDStyles.atsSub]) {
                Text("\(CVData.title.text(locale)) · \(CVData.location.text(locale))")
            }
            Element("p", classes: [GCQDStyles.atsContact]) {
                Link(GCQDData.email, href: "mailto:\(GCQDData.email)")
                Text(" · \(GCQDData.phone) · ")
                Link("gcqd.fr", href: "https://gcqd.fr")
                Text(" · ")
                Link("github.com/g-cqd", href: "https://github.com/g-cqd")
                Text(" · ")
                Link("linkedin.com/in/gcqd", href: "https://www.linkedin.com/in/gcqd")
                Text(" · ")
                Link("aemi.studio", href: "https://aemi.studio")
            }
            downloadsBar(togglePath: togglePath, pdfPath: pdfPath, atsPdfPath: atsPdfPath, txtPath: txtPath, jsonPath: jsonPath)

            Heading(2, isFR ? "Résumé" : "Summary")
            Paragraph(CVData.summary.text(locale))

            Heading(2, isFR ? "Expérience" : "Experience")
            ForEach(CVData.experience) { exp in
                Element("div", classes: [GCQDStyles.atsJob]) {
                    Element("p", classes: [GCQDStyles.atsJobHead]) {
                        Element("strong") { Text("\(exp.role.text(locale)), \(exp.org)") }
                        Element("span") { Text(formatCVSpan(exp.start, exp.end, isFR: isFR, ats: true)) }
                    }
                    Element("p", classes: [GCQDStyles.atsJobMeta]) {
                        let meta = [exp.kind.text(locale), exp.place?.text(locale)].compactMap(\.self).joined(separator: " · ")
                        Text(meta)
                    }
                    Element("ul") {
                        ForEach(exp.points) { pt in Element("li") { Text(pt.text(locale)) } }
                    }
                }
            }

            Heading(2, isFR ? "Formation" : "Education")
            ForEach(CVData.education) { edu in
                Element("div", classes: [GCQDStyles.atsJob]) {
                    Element("p", classes: [GCQDStyles.atsJobHead]) {
                        Element("strong") { Text("\(edu.degree.text(locale)), \(edu.org)") }
                        Element("span") { Text(formatCVSpan(edu.start, edu.end, isFR: isFR, ats: true)) }
                    }
                    if let place = edu.place {
                        Element("p", classes: [GCQDStyles.atsJobMeta]) { Text(place.text(locale)) }
                    }
                    if let focus = edu.focus {
                        Paragraph(focus.text(locale))
                    }
                    Element("p", classes: [GCQDStyles.atsJobMeta]) { Text(edu.topics.text(locale)) }
                }
            }

            Heading(2, isFR ? "Compétences" : "Skills")
            ForEach(CVData.skills.indices) { idx in
                let (k, v) = CVData.skills[idx]
                Element("p", classes: [GCQDStyles.atsKV]) {
                    Element("strong") { Text("\(k.text(locale)): ") }
                    Text(v.text(locale))
                }
            }

            Heading(2, "Open source")
            ForEach(GCQDData.cvProjects) { key in
                if let repo = repos[key] {
                    Element("p", classes: [GCQDStyles.atsKV]) {
                        Element("strong") { Text(repo.name) }
                        if let rel = repo.release { Text(" (\(rel))") }
                        Text(" — \(GCQDData.shortDescriptions[key]?.text(locale) ?? repo.description) — https://github.com/\(repo.owner)/\(repo.name)")
                    }
                }
            }

            Heading(2, isFR ? "Prix & certifications" : "Awards & certifications")
            ForEach(CVData.awards) { item in
                Element("p", classes: [GCQDStyles.atsKV]) {
                    Element("strong") { Text("\(item.name) (\(item.when.text(locale))): ") }
                    Text(item.detail.text(locale))
                }
            }

            Heading(2, isFR ? "Engagements" : "Involvement")
            ForEach(CVData.involvement) { item in
                Element("p", classes: [GCQDStyles.atsKV]) {
                    Element("strong") { Text("\(item.name) (\(item.when.text(locale))): ") }
                    Text(item.detail.text(locale))
                }
            }

            Heading(2, isFR ? "Langues" : "Languages")
            ForEach(CVData.languages.indices) { idx in
                let (k, v) = CVData.languages[idx]
                Element("p", classes: [GCQDStyles.atsKV]) {
                    Element("strong") { Text("\(k.text(locale)): ") }
                    Text(v.text(locale))
                }
            }

            Heading(2, isFR ? "Centres d’intérêt" : "Interests")
            Paragraph(CVData.interests.text(locale))
        }
    }

    @ViewBuilder
    private func downloadsBar(
        togglePath: String,
        pdfPath: String,
        atsPdfPath: String,
        txtPath: String,
        jsonPath: String
    ) -> some View {
        Element("p", classes: [GCQDStyles.downloads]) {
            Link(href: togglePath) { LocalizedText(atsMode ? .cvDesigned : .cvAts) }
            Element("a", attributes: [("href", pdfPath), ("download", "")]) { LocalizedText(.cvPdf) }
            Element("a", attributes: [("href", atsPdfPath), ("download", "")]) { LocalizedText(.cvAtsPdf) }
            Link(href: txtPath) { LocalizedText(.cvTxt) }
            Link(href: jsonPath) { LocalizedText(.cvJson) }
        }
    }

    private func formatCVSpan(_ start: String, _ end: String?, isFR: Bool, ats: Bool) -> String {
        if ats {
            return "\(start) - \(end ?? (isFR ? "aujourd’hui" : "Present"))"
        }
        let s = String(start.prefix(4))
        guard let end else { return isFR ? "\(s) – aujourd’hui" : "\(s) – present" }
        let e = String(end.prefix(4))
        return s == e ? s : "\(s)–\(e)"
    }
}

struct GCQDArchivePage: Page {
    static let routePath = "/archive"
    let posts: [ArchivedPostMeta]

    var metadata: PageMetadata {
        PageMetadata(
            title: "Archive · \(GCQDData.ownerName)",
            description: "Archived articles and earlier projects.",
            openGraphImage: "https://gcqd.fr/assets/og/archive.png"
        )
    }

    var body: some View {
        let byYear = Dictionary(grouping: posts) { String($0.date.prefix(4)) }
        let years = ["2024", "2022", "2021", "2019", "2018"]
        PageShell {
            GCQDHeader(alternatePath: "/fr/")
        } content: {
            Heading(1, "Archive", classes: [GCQDStyles.visuallyHidden])
            Element("p", classes: [GCQDStyles.lede]) {
                Text("Older articles kept at their original URLs, plus earlier web projects.")
            }
            ForEach(years) { year in
                if year == "2019" {
                    LedgerSection(id: "y2019", title: "2019") {
                        Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                            ForEach(GCQDData.olderArticles) { item in
                                Element("li", classes: [GCQDStyles.row]) {
                                    Link(item.title, href: item.url)
                                    Element("span", classes: [GCQDStyles.rowDesc]) {}
                                    Element("span", classes: [GCQDStyles.tag]) { Text("FR") }
                                }
                            }
                        }
                    }
                } else if let list = byYear[year], !list.isEmpty {
                    LedgerSection(id: "y\(year)", title: year) {
                        Element("ul", attributes: [("role", "list")], classes: [GCQDStyles.rows]) {
                            ForEach(list) { post in
                                Element("li", classes: [GCQDStyles.row]) {
                                    Link(post.title, href: post.routePath)
                                    Element("span", classes: [GCQDStyles.rowDesc]) {}
                                    Element("span", classes: [GCQDStyles.rowMeta]) { Text(post.date) }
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
                            Element("span", classes: [GCQDStyles.rowDesc]) {}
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
            openGraphImage: "https://gcqd.fr/assets/og/\(post.ogSlug).png",
            jsonLD: [GCQDData.articleJSONLD(post)]
        )
    }

    var body: some View {
        let rendered = MarkdownHTMLRenderer.render(markdownBody, siteHost: "gcqd.fr")
        let isFR = post.locale.languageCode == "fr"
        let prettyDate = post.displayDate ?? Self.formatDate(post.date, isFR: isFR)
        let readLabel = isFR ? "\(rendered.readingMinutes) min de lecture" : "\(rendered.readingMinutes) min read"
        let badgeLabel = isFR ? "Archivé" : "Archived"

        PageShell {
            GCQDHeader(alternatePath: isFR ? "/" : "/fr/")
        } content: {
            Element("article") {
                Element("header", classes: [GCQDStyles.articleHead]) {
                    Element("p", classes: [GCQDStyles.articleMeta]) {
                        Element("time", attributes: [("datetime", post.date)]) { Text(prettyDate) }
                        Text(" · \(readLabel) · ")
                        Element("span", classes: [GCQDStyles.tag]) { Text(badgeLabel) }
                    }
                    Heading(1, post.title)
                    Element("p", classes: [GCQDStyles.articleLede]) { Text(post.description) }
                    if let thumb = post.thumbnailSVG {
                        Element("img", attributes: [
                            ("src", thumb), ("alt", post.title),
                            ("width", "1440"), ("height", "900"), ("fetchpriority", "high")
                        ], classes: [GCQDStyles.articleThumb])
                    }
                }
                Element("div", classes: [GCQDStyles.prose]) {
                    RawHTML(rendered.html, markdownFallback: markdownBody)
                }
            }
        }
    }

    private static func formatDate(_ iso: String, isFR: Bool) -> String {
        let parts = iso.split(separator: "-")
        guard parts.count == 3, let month = Int(parts[1]), let day = Int(parts[2]), (1 ... 12).contains(month) else {
            return iso
        }
        let months = isFR
            ? ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."]
            : ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        return "\(day) \(months[month - 1]) \(parts[0])"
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
