internal import Esperluette
internal import Foundation

/// Formats dynamic ongoing durations and locale-adapted dates (`en_US` for English, `fr_FR` for French)
/// so ongoing roles, involvement entries, and open ranges stay accurate on every scheduled rebuild.
enum DateDuration {
    static func currentYear(now: Date = Date()) -> Int {
        Calendar(identifier: .gregorian).component(.year, from: now)
    }

    /// Resolves an open-ended range like `"2022–"` to `"2022–2026"` using the current build year.
    static func resolveOngoingRange(_ value: String, now: Date = Date()) -> String {
        guard value.hasSuffix("–") || value.hasSuffix("-") else { return value }
        return "\(value)\(currentYear(now: now))"
    }

    /// Formats a `YYYY-MM` or `YYYY` date string using the locale's conventions
    /// (`Jan 2025` in `en_US`, `janv. 2025` in `fr_FR`, or plain `YYYY` when only a year is provided).
    static func formatYearMonth(_ value: String, locale: LocaleIdentifier) -> String {
        let parts = value.split(separator: "-")
        guard
            parts.count >= 2,
            let year = Int(parts[0]),
            let month = Int(parts[1]),
            (1 ... 12).contains(month)
        else { return value }
        var comps = DateComponents()
        comps.calendar = Calendar(identifier: .gregorian)
        comps.timeZone = TimeZone(secondsFromGMT: 0)
        comps.year = year
        comps.month = month
        comps.day = 15
        guard let date = comps.date else { return value }
        return date.formatted(.dateTime.month(.abbreviated).year().locale(locale.foundationLocale))
    }

    /// Formats a rounded human-readable duration from a `YYYY` or `YYYY-MM` start string up to `now`:
    /// - Below 1 year (`< 12` months): whole months (`"6 mos"` / `"6 mois"`).
    /// - 1 year and above (`>= 12` months): rounded to nearest integer year (`"2 yrs"` / `"2 ans"`).
    static func elapsed(since start: String, locale: LocaleIdentifier, now: Date = Date()) -> String? {
        let parts = start.split(separator: "-")
        guard let startYear = parts.first.flatMap({ Int($0) }) else { return nil }
        let cal = Calendar(identifier: .gregorian)
        let nowYear = cal.component(.year, from: now)
        let nowMonth = cal.component(.month, from: now)
        let isFR = locale.languageCode == "fr"
        let foundationLocale = locale.foundationLocale

        if parts.count >= 2, let startMonth = Int(parts[1]), (1 ... 12).contains(startMonth) {
            let totalMonths = max(1, (nowYear - startYear) * 12 + (nowMonth - startMonth))
            if totalMonths < 12 {
                let count = totalMonths.formatted(.number.locale(foundationLocale))
                if isFR { return "\(count) mois" }
                return totalMonths == 1 ? "\(count) mo" : "\(count) mos"
            }
            let roundedYears = max(1, Int((Double(totalMonths) / 12.0).rounded()))
            return formatYears(roundedYears, isFR: isFR, locale: foundationLocale)
        }

        let years = max(1, nowYear - startYear)
        return formatYears(years, isFR: isFR, locale: foundationLocale)
    }

    /// Formats an ongoing `"Since YYYY"` / `"Depuis YYYY"` label paired with its rounded duration.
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

    private static func formatYears(_ years: Int, isFR: Bool, locale: Locale) -> String {
        let count = years.formatted(.number.locale(locale))
        if isFR {
            return years == 1 ? "\(count) an" : "\(count) ans"
        }
        return years == 1 ? "\(count) yr" : "\(count) yrs"
    }
}
