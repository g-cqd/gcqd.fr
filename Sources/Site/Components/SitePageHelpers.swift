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
        ul {
            for row in rows {
                li {
                    if row.relMe {
                        a(row.label, href: row.href, .rel(.me))
                    } else {
                        a(row.label, href: row.href)
                    }
                    span(row.detail).class(SiteClasses.desc)
                    if let meta = row.meta {
                        span(meta, classes: row.metaClasses)
                    }
                }
                .class(SiteClasses.row)
                .class(when: row.meta == nil, CardLayoutClasses.rowFit)
            }
        }
        .class(SiteClasses.rows, ThemeClasses.plainList)
    }

    static func cvEntry(
        org: String,
        url: String?,
        span spanText: String,
        roleOrDegree: String,
        meta: String?,
        focus: String? = nil,
        topics: String? = nil,
        bullets: [String] = []
    ) -> HTMLListItems {
        li {
            p {
                if let url {
                    a(org, href: url).class(CVClasses.org)
                } else {
                    Esperluette.span(org).class(CVClasses.org)
                }
                Esperluette.span(spanText).class(CVClasses.when)
            }
            .class(CVClasses.line)
            p { roleOrDegree }
            if let meta, !meta.isEmpty {
                p { meta }.class(CVClasses.metaLine)
            }
            if let focus {
                p { focus }.class(CVClasses.focus)
            }
            if let topics {
                p { topics }.class(CVClasses.topics)
            }
            if !bullets.isEmpty {
                ul {
                    for pt in bullets { li { pt } }
                }
                .class(CVClasses.points)
            }
        }
        .class(CVClasses.entry)
    }

    static func cvLabeledSection(id: String, title: String, rows: [CVLabeledRow]) -> SiteLedgerSection {
        SiteLedgerSection(id: id, title: .verbatim(title)) {
            ul {
                for row in rows {
                    li {
                        span {
                            if let url = row.url {
                                a(row.label, href: url).class(CVClasses.k)
                            } else {
                                span(row.label).class(CVClasses.k)
                            }
                            " "
                            span(row.detail).class(CVClasses.v)
                        }
                        if !row.languagePills.isEmpty {
                            span {
                                for lang in row.languagePills {
                                    span {
                                        span {}
                                            .class(SiteClasses.langDot, SiteClasses.languageColorClass(lang))
                                            .ariaHidden()
                                        lang
                                    }
                                    .class(SiteClasses.langPill)
                                }
                            }
                            .class(SiteClasses.langPills)
                        } else if let trailing = row.trailing {
                            span(trailing, classes: row.trailingClasses)
                        }
                    }
                    .class(CVClasses.named)
                    .class(when: row.url != nil, CVClasses.namedLink)
                }
            }
            .class(ThemeClasses.plainList)
        }
    }

    static func atsEntryList(_ items: [ATSEntryItem]) -> HTMLFlow {
        HTMLFlow {
            for item in items {
                div {
                    p {
                        strong { item.heading }
                        span(item.span)
                    }
                    .class(ATSClasses.atsJobHead)
                    if let meta = item.meta, !meta.isEmpty {
                        p { meta }.class(ATSClasses.atsJobMeta)
                    }
                    if let summary = item.summary {
                        p { summary }
                    }
                    if let topics = item.topics {
                        p { topics }.class(ATSClasses.atsJobMeta)
                    }
                    if !item.bullets.isEmpty {
                        ul {
                            for pt in item.bullets { li { pt } }
                        }
                    }
                }
                .class(ATSClasses.atsJob)
            }
        }
    }
}
