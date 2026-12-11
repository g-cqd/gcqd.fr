internal import Esperluette

struct CVDownloadsBar: View {
    let atsMode: Bool
    @Environment(\.localeIdentifier) private var locale

    var body: some View {
        p {
            if atsMode {
                SiteLink(to: CVPage.self) { Text(.cvDesigned) }
            } else {
                SiteLink(to: CVATSPage.self) { Text(.cvAts) }
            }
            a(href: SiteURLs.cvArtifactPath(stem: "cv", ext: "pdf", locale: locale), .download()) { Text(.cvPdf) }
            a(href: SiteURLs.cvArtifactPath(stem: "cv-ats", ext: "pdf", locale: locale), .download()) {
                Text(.cvAtsPdf)
            }
            a(href: SiteURLs.cvArtifactPath(stem: "cv", ext: "txt", locale: locale)) { Text(.cvTxt) }
            a(href: SiteURLs.cvArtifactPath(stem: "cv", ext: "json", locale: locale)) { Text(.cvJson) }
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
