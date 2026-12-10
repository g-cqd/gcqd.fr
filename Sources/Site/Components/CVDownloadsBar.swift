internal import Esperluette

struct CVDownloadsBar: View {
    let locale: LocaleIdentifier
    let atsMode: Bool

    var body: some View {
        let isFR = locale.languageCode == "fr"
        let togglePath = atsMode ? (isFR ? "/fr/about" : "/about") : (isFR ? "/fr/cv/ats" : "/cv/ats")
        let suffix = isFR ? ".fr" : ""
        HTMLFlow.p(classes: .class(CVClasses.downloads)) {
            HTMLPhrasing.a(href: togglePath) { Text(atsMode ? .cvDesigned : .cvAts) }
            HTMLPhrasing.a(href: "/cv\(suffix).pdf", .download()) { Text(.cvPdf) }
            HTMLPhrasing.a(href: "/cv-ats\(suffix).pdf", .download()) { Text(.cvAtsPdf) }
            HTMLPhrasing.a(href: "/cv\(suffix).txt") { Text(.cvTxt) }
            HTMLPhrasing.a(href: "/cv\(suffix).json") { Text(.cvJson) }
        }
    }
}

struct ATSContactHeader: View {
    let model: CVViewModel
    let locale: LocaleIdentifier

    var body: some View {
        HTMLFlow.h1 { model.ownerName }
        HTMLFlow.p(classes: .class(ATSClasses.atsSub)) { model.subtitle }
        HTMLFlow.p(classes: .class(ATSClasses.atsContact)) {
            HTMLPhrasing.a(href: "mailto:\(model.email)") { model.email }
            " · "
            HTMLPhrasing.a(href: model.phoneTelURL) { model.phone }
            for link in model.contactLinks {
                " · "
                HTMLPhrasing.a(href: link.href) { link.label }
            }
        }
        CVDownloadsBar(locale: locale, atsMode: true)
    }
}
