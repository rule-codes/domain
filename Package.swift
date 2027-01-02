// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "domain",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Domain", targets: ["Domain"])
    ],
    traits: [
        .trait(name: "Coder", description: "Domain names as coder's Textual, which states their text for every format")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5890", branch: "main"),
    ],
    targets: [
        .target(
            name: "Domain",
            dependencies: [
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 5890", package: "ietf-rfc-5890"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "Domain Tests",
            dependencies: [
                .target(name: "Domain"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
