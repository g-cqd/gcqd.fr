// swift-tools-version: 6.4
import PackageDescription

let useLocalDeps = Context.environment["ESPERLUETTE_LOCAL_DEPS"] != nil

let esperluetteDep: Package.Dependency =
    useLocalDeps
    ? .package(name: "Esperluette", path: "../../family/Esperluette")
    : .package(url: "https://github.com/g-cqd/Esperluette.git", branch: "main")

let package = Package(
    name: "Site",
    defaultLocalization: "en",
    platforms: [.macOS("15.6")],
    dependencies: [
        esperluetteDep
    ],
    targets: [
        .executableTarget(
            name: "Site",
            dependencies: [
                .product(name: "Esperluette", package: "Esperluette")
            ],
            resources: [
                .process("Resources/Localizable.xcstrings"),
                .copy("Resources/site.json"),
                .copy("Resources/cv.json")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .treatAllWarnings(as: .error),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility")
            ],
            plugins: [
                .plugin(name: "EsperluetteLocalizationPlugin", package: "Esperluette")
            ]
        ),
        .testTarget(
            name: "SiteTests",
            dependencies: [
                "Site",
                .product(name: "Esperluette", package: "Esperluette")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .treatAllWarnings(as: .error),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility")
            ]
        )
    ]
)
