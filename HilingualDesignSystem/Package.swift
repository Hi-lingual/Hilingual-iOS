// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "HilingualDesignSystem",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "HilingualDesignSystem",
            targets: ["HilingualDesignSystem"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.6.0")
    ],
    targets: [
        .target(
            name: "HilingualDesignSystem",
            dependencies: [
                .product(name: "SnapKit", package: "SnapKit")
            ],
            resources: [
                .process("Resources/Font")
            ]
        )
    ]
)
