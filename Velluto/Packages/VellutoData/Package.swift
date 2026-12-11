// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "VellutoData",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "VellutoData", targets: ["VellutoData"])
    ],
    dependencies: [
        .package(path: "../VellutoDomain"),
        .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0"),

    ],
    targets: [
        .target(
            name: "VellutoData",
            dependencies: [
                .product(name: "VellutoDomain", package: "VellutoDomain"),
                .product(name: "Supabase", package: "supabase-swift"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
                .enableUpcomingFeature("InferIsolatedConformances"),
            ]
        )
    ]
)
