// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-notary",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Apple Notary", targets: ["Apple Notary"]),
        .library(name: "Apple Notary HTTP Client", targets: ["Apple Notary HTTP Client"]),
        .library(name: "Apple Notary Release", targets: ["Apple Notary Release"]),
        .library(name: "Apple Notary Test Support", targets: ["Apple Notary Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Apple Notary HTTP Client: the origin and the ES256 token of an App Store Connect API key over http-client"),
        .trait(
            name: "Release",
            description: "Apple Notary Release: the answer to release's notarization contract, over this API, Amazon S3 and the stapler",
            enabledTraits: ["HTTPClient"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/apple", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "Form", "JSON"]),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/form", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5915", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5958", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7468", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-186-5", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180-4", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/amazon-signature", branch: "main"),
        .package(
            url: "https://github.com/rule-interfaces/amazon-s3",
            branch: "main",
            traits: [.trait(name: "HTTPClient", condition: .when(traits: ["Release"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/file-system",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["Release"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/process",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["Release"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/release",
            branch: "main",
            traits: [.trait(name: "App", condition: .when(traits: ["Release"]))]
        ),
    ],
    targets: [
        .target(
            name: "Apple Notary",
            dependencies: [
                .product(name: "Apple", package: "apple"),
                .product(name: "Interface", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Form", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Form", package: "form"),
                .product(name: "Form Macros", package: "form"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Apple Notary HTTP Client",
            dependencies: [
                .target(name: "Apple Notary"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client Interface", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 5915", package: "ietf-rfc-5915", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 5958", package: "ietf-rfc-5958", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 7468", package: "ietf-rfc-7468", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
                .product(name: "ISO 8825", package: "iso-8825", condition: .when(traits: ["HTTPClient"])),
                .product(name: "NIST FIPS 186-5", package: "nist-fips-186-5", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .target(
            name: "Apple Notary Release",
            dependencies: [
                .target(name: "Apple Notary"),
                .target(name: "Apple Notary HTTP Client"),
                .product(name: "Amazon S3", package: "amazon-s3", condition: .when(traits: ["Release"])),
                .product(name: "Amazon S3 HTTP Client", package: "amazon-s3", condition: .when(traits: ["Release"])),
                .product(name: "Amazon Signature", package: "amazon-signature", condition: .when(traits: ["Release"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4 Digest", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4 Digest", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "File System Interface", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["Release"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["Release"])),
                .product(name: "HTTP Client Interface", package: "http-client", condition: .when(traits: ["Release"])),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123", condition: .when(traits: ["Release"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Release"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["Release"])),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Release"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Release"])),
                .product(name: "Process", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Process Interface", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
            ]
        ),
        .target(
            name: "Apple Notary Test Support",
            dependencies: [
                .target(name: "Apple Notary"),
                .product(name: "Interface Test Support", package: "interface"),
            ]
        ),
        .testTarget(
            name: "Apple Notary Tests",
            dependencies: [
                .target(name: "Apple Notary"),
                .target(name: "Apple Notary Release"),
                .target(name: "Apple Notary HTTP Client"),
                .target(name: "Apple Notary Test Support"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client Interface", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "JSON", package: "json"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "NIST FIPS 186-5", package: "nist-fips-186-5"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "File System Interface", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Release"])),
                .product(name: "Process", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Process Interface", package: "process", condition: .when(traits: ["Release"])),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
                .product(name: "Amazon S3", package: "amazon-s3", condition: .when(traits: ["Release"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
                .product(name: "FIPS 180-4 Digest", package: "nist-fips-180-4", condition: .when(traits: ["Release"])),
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
