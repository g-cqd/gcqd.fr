internal import Esperluette

struct CVDownloadsBar: View {
    let atsMode: Bool
    @Environment(\.localeIdentifier) private var locale

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let suffix = isFR ? ".fr" : ""
        p {
            if atsMode {
                SiteLink(to: CVPage.self) { Text(.cvDesigned) }
            } else {
                SiteLink(to: CVATSPage.self) { Text(.cvAts) }
            }
            a(href: "/cv\(suffix).pdf", .download()) { Text(.cvPdf) }
            a(href: "/cv-ats\(suffix).pdf", .download()) { Text(.cvAtsPdf) }
            a(href: "/cv\(suffix).txt") { Text(.cvTxt) }
            a(href: "/cv\(suffix).json") { Text(.cvJson) }
        }
        .class(CVClasses.downloads)
    }
}

struct ATSContactHeader: View {
    let model: CVViewModel

    var body: some View {
        h1 { model.ownerName }
        p { model.subtitle }.class(ATSClasses.atsSub)
        p {
            a(model.email, href: "mailto:\(model.email)")
            " · "
            a(model.phone, href: model.phoneTelURL)
            for link in model.contactLinks {
                " · "
                a(link.label, href: link.href)
            }
        }
        .class(ATSClasses.atsContact)
        CVDownloadsBar(atsMode: true)
    }
}
