internal import Esperluette

struct LedgerRowItem: Sendable {
    let href: String
    let label: String
    let detail: String
    let meta: String?
    let metaClasses: ClassList
    let relMe: Bool

    init(
        href: String,
        label: String,
        detail: String = "",
        meta: String? = nil,
        metaClasses: ClassList = .class(SiteClasses.meta),
        relMe: Bool = false
    ) {
        self.href = href
        self.label = label
        self.detail = detail
        self.meta = meta
        self.metaClasses = metaClasses
        self.relMe = relMe
    }
}

struct CVLabeledRow: Sendable {
    let label: String
    let url: String?
    let detail: String
    let trailing: String?
    let trailingClasses: ClassList
    let languagePills: [String]

    init(
        label: String,
        url: String? = nil,
        detail: String,
        trailing: String? = nil,
        trailingClasses: ClassList = .class(CVClasses.when),
        languagePills: [String] = []
    ) {
        self.label = label
        self.url = url
        self.detail = detail
        self.trailing = trailing
        self.trailingClasses = trailingClasses
        self.languagePills = languagePills
    }
}

struct ATSEntryItem: Sendable {
    let heading: String
    let span: String
    let meta: String?
    let summary: String?
    let topics: String?
    let bullets: [String]
}

enum SitePageHelpers {
    static func personMetadata(
        title: String,
        description: String,
        ogSlug: String,
        locale: LocaleIdentifier
    ) -> PageMetadata {
        let lang = locale.languageCode == "fr" ? "fr" : "en"
        return PageMetadata(
            title: title,
            description: description,
            openGraphImage: "https://gcqd.fr/assets/og/\(ogSlug)-\(lang).png",
            jsonLD: [JSONLDEncoder.encode(SiteContent.shared.personEntity(locale: locale))]
        )
    }

    static func localizedPageTitle(_ resource: LocalizedResource, locale: LocaleIdentifier) -> String {
        "\(L10n.string(resource, locale: locale)) · \(SiteContent.shared.ownerName)"
    }

    static func aboutMetadata(locale: LocaleIdentifier) -> PageMetadata {
        personMetadata(
            title: localizedPageTitle(.navAbout, locale: locale),
            description: L10n.string(.metaAboutDescription, locale: locale),
            ogSlug: "cv",
            locale: locale
        )
    }

    static func personWithCatalogMetadata(
        title: String,
        description: String,
        ogSlug: String,
        locale: LocaleIdentifier,
        repos: [String: GitHubRepo]
    ) -> PageMetadata {
        let base = personMetadata(title: title, description: description, ogSlug: ogSlug, locale: locale)
        var ld = base.jsonLD
        if let catalogLD = ProjectCatalogExports.catalogJSONLD(repos: repos) {
            ld.append(catalogLD)
        }
        return PageMetadata(
            title: base.title,
            description: base.description,
            openGraphImage: base.openGraphImage,
            jsonLD: ld
        )
    }

    static func radioInputs(name: String, ids: [String], defaultID: String) -> HTMLFlow {
        HTMLFlow(
            ids.map { id in
                var attrs: [HTMLAttribute] = [.type("radio"), .custom("name", name), .id(id), .data("markdown", "skip")]
                if id == defaultID { attrs.append(.custom("checked")) }
                return .element(tag: "input", isVoid: true, isAnchor: false, attributes: attrs, children: [])
            }
        )
    }

    static func ledgerListSection(id: String, title: HTMLTextValue, rows: [LedgerRowItem]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: title) {
            ledgerList(rows)
        }
    }

    static func ledgerList(_ rows: [LedgerRowItem]) -> HTMLFlow {
        HTMLFlow.ul(classes: ClassList([.cssClass(SiteClasses.rows), .cssClass(ThemeClasses.plainList)])) {
            HTMLListItems.forEach(rows) { row in
                let classes: ClassList =
                    row.meta == nil
                    ? ClassList([.cssClass(SiteClasses.row), .cssClass(CardLayoutClasses.rowFit)])
                    : .class(SiteClasses.row)
                HTMLListItems.li(classes: classes) {
                    if row.relMe {
                        HTMLFlow.a(href: row.href, .rel(.me)) { row.label }
                    } else {
                        HTMLFlow.a(href: row.href) { row.label }
                    }
                    HTMLFlow.span(classes: .class(SiteClasses.desc)) { row.detail }
                    if let meta = row.meta {
                        HTMLFlow.span(classes: row.metaClasses) { meta }
                    }
                }
            }
        }
    }

    static func cvEntry(
        org: String,
        url: String?,
        span: String,
        roleOrDegree: String,
        meta: String?,
        focus: String? = nil,
        topics: String? = nil,
        bullets: [String] = []
    ) -> HTMLListItems {
        HTMLListItems.li(classes: .class(CVClasses.entry)) {
            HTMLFlow.p(classes: .class(CVClasses.line)) {
                if let url {
                    HTMLPhrasing.a(href: url, classes: .class(CVClasses.org)) { org }
                } else {
                    HTMLPhrasing.span(classes: .class(CVClasses.org)) { org }
                }
                HTMLPhrasing.span(classes: .class(CVClasses.when)) { span }
            }
            HTMLFlow.p { roleOrDegree }
            if let meta, !meta.isEmpty {
                HTMLFlow.p(classes: .class(CVClasses.metaLine)) { meta }
            }
            if let focus {
                HTMLFlow.p(classes: .class(CVClasses.focus)) { focus }
            }
            if let topics {
                HTMLFlow.p(classes: .class(CVClasses.topics)) { topics }
            }
            if !bullets.isEmpty {
                HTMLFlow.ul(classes: .class(CVClasses.points)) {
                    HTMLListItems.forEach(bullets) { pt in HTMLListItems.li { pt } }
                }
            }
        }
    }

    static func cvLabeledSection(id: String, title: String, rows: [CVLabeledRow]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: .verbatim(title)) {
            HTMLFlow.ul(classes: .class(ThemeClasses.plainList)) {
                HTMLListItems.forEach(rows) { row in
                    let classes: ClassList =
                        row.url != nil
                        ? ClassList([.cssClass(CVClasses.named), .cssClass(CVClasses.namedLink)])
                        : .class(CVClasses.named)
                    HTMLListItems.li(classes: classes) {
                        HTMLFlow.span {
                            if let url = row.url {
                                HTMLPhrasing.a(href: url, classes: .class(CVClasses.k)) { row.label }
                            } else {
                                HTMLPhrasing.span(classes: .class(CVClasses.k)) { row.label }
                            }
                            " "
                            HTMLPhrasing.span(classes: .class(CVClasses.v)) { row.detail }
                        }
                        if !row.languagePills.isEmpty {
                            HTMLFlow.span(classes: .class(SiteClasses.langPills)) {
                                for lang in row.languagePills {
                                    HTMLPhrasing.span(classes: .class(SiteClasses.langPill)) {
                                        HTMLPhrasing.span(
                                            classes: ClassList([
                                                .cssClass(SiteClasses.langDot),
                                                .cssClass(SiteClasses.languageColorClass(lang))
                                            ]),
                                            .ariaHidden()
                                        ) {}
                                        lang
                                    }
                                }
                            }
                        } else if let trailing = row.trailing {
                            HTMLFlow.span(classes: row.trailingClasses) { trailing }
                        }
                    }
                }
            }
        }
    }

    static func atsEntryList(_ items: [ATSEntryItem]) -> HTMLFlow {
        HTMLFlow.forEach(items) { item in
            HTMLFlow.div(classes: .class(ATSClasses.atsJob)) {
                HTMLFlow.p(classes: .class(ATSClasses.atsJobHead)) {
                    HTMLPhrasing.strong { item.heading }
                    HTMLPhrasing.span { item.span }
                }
                if let meta = item.meta, !meta.isEmpty {
                    HTMLFlow.p(classes: .class(ATSClasses.atsJobMeta)) { meta }
                }
                if let summary = item.summary {
                    HTMLFlow.p { summary }
                }
                if let topics = item.topics {
                    HTMLFlow.p(classes: .class(ATSClasses.atsJobMeta)) { topics }
                }
                if !item.bullets.isEmpty {
                    HTMLFlow.ul {
                        HTMLListItems.forEach(item.bullets) { pt in HTMLListItems.li { pt } }
                    }
                }
            }
        }
    }
}
