// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HilingualAds",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "HilingualAds",
            targets: ["HilingualAds"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git", from: "13.1.0"),
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.6.0"),
        .package(name: "HilingualCore", path: "../HilingualCore")
    ],
    targets: [
        .target(
            name: "HilingualAds",
            dependencies: [
                "HilingualCore",
                .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads"),
                .product(name: "SnapKit", package: "SnapKit")
            ]
        )
    ]
)
