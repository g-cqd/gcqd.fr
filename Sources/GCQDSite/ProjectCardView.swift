internal import Esperluette
internal import EsperluetteTheme

/// Site-specific GitHub preview card component for gcqd.fr (softened sparkline + hugged capsule).
struct ProjectCardView: ScopedView {
    let repo: GitHubRepo
    let fullKey: String

    func body(in scope: RenderScope) -> some View {
        let locale = scope.route.locale
        let weekly = repo.weekly_commits ?? []
        let commits = weekly.reduce(0, +)
        let about = locale.languageCode == "en" && !repo.description.isEmpty
            ? repo.description
            : (GCQDData.shortDescriptions[fullKey]?.text(locale) ?? repo.description)

        return Element("li") {
            Link(href: "https://github.com/\(fullKey)", classes: [GCQDStyles.card]) {
                Element("span", classes: [GCQDStyles.cardOwner]) { Text("\(repo.owner)/") }
                Element("span", classes: [GCQDStyles.cardRepo]) { Text(repo.name) }
                Element("span", classes: [GCQDStyles.cardAbout]) { Text(about) }
                RawHTML(Self.sparklineSVG(weekly: weekly))
                Element("span", classes: [GCQDStyles.cardFacts]) {
                    if let rel = repo.release {
                        Element("span", classes: [GCQDStyles.mono]) { Text(rel) }
                    }
                    if commits > 0 {
                        Element("span") {
                            Element("b") { Text(Self.formatNumber(commits, locale: locale)) }
                            Text(Self.commitsSuffix(commits, locale: locale))
                        }
                    }
                    if let updated = Self.formatUpdated(repo.pushed, locale: locale) {
                        Element("span") { Text(updated) }
                    }
                }
                RawHTML(Self.capsuleHTML(languages: repo.languages))
            }
        }
    }

    /// Monotone Fritsch-Carlson cubic spline with `rounding = 0.45` (softened peaks, crisp slopes).
    private static func sparklineSVG(weekly: [Int]) -> String {
        guard !weekly.isEmpty else { return "" }
        let firstActive = weekly.firstIndex(where: { $0 > 0 }) ?? 0
        let sliceStart = max(0, min(firstActive, max(0, weekly.count - 8)))
        let drawn = Array(weekly[sliceStart...])
        guard let top = drawn.max(), top > 0, drawn.count >= 2 else { return "" }

        let n = drawn.count
        let pts: [(Double, Double)] = drawn.enumerated().map { idx, val in
            (Double(idx) * 100.0 / Double(n - 1), 31.0 - (Double(val) / Double(top)) * 29.0)
        }
        let d = (0 ..< (n - 1)).map { i in (pts[i + 1].1 - pts[i].1) / (pts[i + 1].0 - pts[i].0) }
        var m = [Double](repeating: 0, count: n)
        m[0] = d[0]
        m[n - 1] = d[n - 2]
        for i in 1 ..< (n - 1) {
            m[i] = (d[i - 1] * d[i] <= 0) ? 0 : (d[i - 1] + d[i]) * 0.5
        }
        for i in 0 ..< (n - 1) {
            if d[i] == 0 {
                m[i] = 0
                m[i + 1] = 0
                continue
            }
            let a = m[i] / d[i]
            let b = m[i + 1] / d[i]
            let h = a * a + b * b
            if h > 9 {
                let k = 3.0 / h.squareRoot()
                m[i] = k * a * d[i]
                m[i + 1] = k * b * d[i]
            }
        }
        let rounding = 0.45
        var path = "M0,32 L\(fmt2(pts[0].0)),\(fmt2(pts[0].1))"
        for i in 0 ..< (n - 1) {
            let (x0, y0) = pts[i]
            let (x1, y1) = pts[i + 1]
            let dx = (x1 - x0) / 3.0 * rounding
            path += " C\(fmt2(x0 + dx)),\(fmt2(y0 + m[i] * dx)) \(fmt2(x1 - dx)),\(fmt2(y1 - m[i + 1] * dx)) \(fmt2(x1)),\(fmt2(y1))"
        }
        path += " L100,32 Z"
        return #"<svg class="spark" viewBox="0 0 100 32" preserveAspectRatio="none" aria-hidden="true"><path d="\#(path)" fill="currentColor"/></svg>"#
    }

    private static func capsuleHTML(languages: [String: Int]) -> String {
        let total = Double(max(1, languages.values.reduce(0, +)))
        let filtered = languages
            .sorted { $0.value > $1.value }
            .compactMap { name, bytes -> (String, Double)? in
                let share = Double(bytes) / total
                return share >= 0.03 ? (name, share) : nil
            }
        guard !filtered.isEmpty else { return "" }
        let keptTotal = filtered.reduce(0.0) { $0 + $1.1 }
        let gap = 0.45
        let usable = max(1.0, 100.0 - gap * Double(max(0, filtered.count - 1)))
        var cursor = 0.0
        var rects = ""
        for (idx, item) in filtered.enumerated() {
            let width = (item.1 / keptTotal) * usable
            let color = GCQDData.languageColors[item.0] ?? "#9a9a9a"
            rects += #"<rect x="\#(fmt2(cursor))" y="0" width="\#(fmt2(width))" height="4" fill="\#(color)"/>"#
            cursor += width + (idx + 1 < filtered.count ? gap : 0)
        }
        return #"<svg class="capsule" viewBox="0 0 100 4" preserveAspectRatio="none" aria-hidden="true">\#(rects)</svg>"#
    }

    private static func fmt2(_ value: Double) -> String {
        let scaled = Int((value * 100.0).rounded())
        let sign = scaled < 0 ? "-" : ""
        let absVal = abs(scaled)
        let whole = absVal / 100
        let frac = absVal % 100
        return frac < 10 ? "\(sign)\(whole).0\(frac)" : "\(sign)\(whole).\(frac)"
    }

    private static func formatNumber(_ value: Int, locale: LocaleIdentifier) -> String {
        let sep = locale.languageCode == "fr" ? "\u{202F}" : ","
        let digits = String(value)
        guard digits.count > 3 else { return digits }
        var out = ""
        for (idx, ch) in digits.reversed().enumerated() {
            if idx > 0, idx % 3 == 0 { out.append(contentsOf: sep.reversed()) }
            out.append(ch)
        }
        return String(out.reversed())
    }

    private static func commitsSuffix(_ count: Int, locale: LocaleIdentifier) -> String {
        if locale.languageCode == "fr" {
            return count == 1 ? " commit cette année" : " commits cette année"
        }
        return count == 1 ? " commit this year" : " commits this year"
    }

    private static func formatUpdated(_ iso: String, locale: LocaleIdentifier) -> String? {
        let parts = iso.prefix(7).split(separator: "-")
        guard parts.count == 2, let month = Int(parts[1]), (1 ... 12).contains(month) else { return nil }
        let year = parts[0]
        let enMonths = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        let frMonths = ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."]
        if locale.languageCode == "fr" {
            return "Mis à jour \(frMonths[month - 1]) \(year)"
        }
        return "Updated \(enMonths[month - 1]) \(year)"
    }
}

struct GCQDHeader: ScopedView {
    let alternatePath: String

    func body(in scope: RenderScope) -> some View {
        let isFR = scope.route.locale.languageCode == "fr"
        let home = isFR ? "/fr/" : "/"
        let cv = isFR ? "/fr/cv" : "/cv"
        let path = scope.route.path
        let isCV = path == "/cv" || path == "/fr/cv" || path == "/cv/ats" || path == "/fr/cv/ats"
        let isArchive = path == "/archive"
        return TupleView(
            Link(GCQDData.ownerName, href: home, classes: [ThemeTokens.brand]),
            Element("nav") {
                if isCV {
                    Element("a", attributes: [("href", cv), ("aria-current", "page")]) {
                        LocalizedText(.navCv)
                    }
                } else {
                    Link(href: cv) { LocalizedText(.navCv) }
                }
                if isArchive {
                    Element("a", attributes: [("href", "/archive"), ("aria-current", "page")]) {
                        LocalizedText(.navArchive)
                    }
                } else {
                    Link(href: "/archive") { LocalizedText(.navArchive) }
                }
                Link(href: alternatePath) { LocalizedText(.navLangOther) }
            }.aria("label", "Site")
        )
    }
}
