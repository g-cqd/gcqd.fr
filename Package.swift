// swift-tools-version: 6.4
import PackageDescription

let useLocalDeps = Context.environment["ESPERLUETTE_LOCAL_DEPS"] != nil

let esperluetteDep: Package.Dependency =
    useLocalDeps
    ? .package(name: "Esperluette", path: "../../family/Esperluette")
    : .package(url: "https://github.com/g-cqd/Esperluette.git", branch: "main")

let package = Package(
    name: "GCQDSite",
    platforms: [.macOS("15.6")],
    dependencies: [
        esperluetteDep,
        .package(url: "https://github.com/apple/swift-argument-parser.git", exact: "1.8.2")
    ],
    targets: [
        .executableTarget(
            name: "GCQDSite",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Esperluette", package: "Esperluette"),
                .product(name: "EsperluetteTheme", package: "Esperluette")
            ],
            resources: [.copy("Localizable.xcstrings")],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .treatAllWarnings(as: .error),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility")
            ],
            plugins: [
                .plugin(name: "EsperluetteLocalizationPlugin", package: "Esperluette")
            ]
        )
    ]
)
