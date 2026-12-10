internal import Esperluette
internal import Foundation

/// Formats dynamic ongoing durations against the build date so ongoing roles,
/// involvement entries, and studio spans stay accurate on every scheduled rebuild.
enum DateDuration {
    static func currentYear(now: Date = Date()) -> Int {
        Calendar(identifier: .gregorian).component(.year, from: now)
    }

    /// Resolves an open-ended range like `"2022–"` to `"2022–2026"` using the current build year.
    static func resolveOngoingRange(_ value: String, now: Date = Date()) -> String {
        guard value.hasSuffix("–") || value.hasSuffix("-") else { return value }
        return "\(value)\(currentYear(now: now))"
    }

    /// Formats a compact human-readable duration from a `YYYY` or `YYYY-MM` start string
    /// up to `now` (e.g. `"1 yr 11 mos"` / `"1 an 11 mois"`, `"7 yrs"` / `"7 ans"`).
    static func elapsed(since start: String, locale: LocaleIdentifier, now: Date = Date()) -> String? {
        let parts = start.split(separator: "-")
        guard let startYear = parts.first.flatMap({ Int($0) }) else { return nil }
        let cal = Calendar(identifier: .gregorian)
        let nowYear = cal.component(.year, from: now)
        let nowMonth = cal.component(.month, from: now)
        let isFR = locale.languageCode == "fr"

        if parts.count >= 2, let startMonth = Int(parts[1]), (1 ... 12).contains(startMonth) {
            let totalMonths = max(1, (nowYear - startYear) * 12 + (nowMonth - startMonth))
            let years = totalMonths / 12
            let months = totalMonths % 12
            return formatYearsMonths(years: years, months: months, isFR: isFR)
        }

        let years = max(1, nowYear - startYear)
        return formatYearsMonths(years: years, months: 0, isFR: isFR)
    }

    /// Formats an ongoing `"Since YYYY"` / `"Depuis YYYY"` label paired with its live duration.
    static func formatSince(
        _ start: String,
        locale: LocaleIdentifier,
        ats: Bool,
        now: Date = Date()
    ) -> String {
        let year = String(start.prefix(4))
        let raw = L10n.string(.dateSince(year), locale: locale)
        let base = raw.prefix(1).uppercased() + raw.dropFirst()
        guard let dur = elapsed(since: start, locale: locale, now: now) else { return base }
        return ats ? "\(base) (\(dur))" : "\(base)\(Typography.separator(ats: false))\(dur)"
    }

    private static func formatYearsMonths(years: Int, months: Int, isFR: Bool) -> String {
        var components: [String] = []
        if years > 0 {
            if isFR {
                components.append(years == 1 ? "1 an" : "\(years) ans")
            } else {
                components.append(years == 1 ? "1 yr" : "\(years) yrs")
            }
        }
        if months > 0 {
            if isFR {
                components.append("\(months) mois")
            } else {
                components.append(months == 1 ? "1 mo" : "\(months) mos")
            }
        }
        return components.joined(separator: " ")
    }
}
