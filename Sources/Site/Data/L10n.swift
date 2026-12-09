internal import Esperluette
internal import Foundation

enum L10n {
    private static let registry: StringCatalogRegistry = {
        var reg = StringCatalogRegistry()
        let candidates: [URL] = [
            Bundle.module.url(forResource: "Localizable", withExtension: "xcstrings"),
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Resources/Localizable.xcstrings"),
            URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                .appendingPathComponent("Sources/Site/Resources/Localizable.xcstrings")
        ]
        .compactMap(\.self)
        for url in candidates {
            if let data = try? Data(contentsOf: url), let catalog = try? StringCatalog.decode(from: Array(data)) {
                reg.register(catalog)
                break
            }
        }
        return reg
    }()

    static func string(_ resource: LocalizedResource, locale: LocaleIdentifier) -> String {
        registry.resolve(resource, locale: locale)
    }
}
