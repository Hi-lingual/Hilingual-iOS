// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "HilingualPresentation",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "HilingualPresentation",
            targets: ["HilingualPresentation"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "12.5.0"),
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.6.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.4.0"),
        .package(url: "https://github.com/airbnb/lottie-spm.git", from: "4.5.2"),
        .package(name: "HilingualDomain", path: "../HilingualDomain"),
        .package(name: "HilingualCore", path: "../HilingualCore"),
        .package(name: "HilingualAds", path: "../HilingualAds"),
        .package(name: "HilingualDesignSystem", path: "../HilingualDesignSystem")
    ],
    targets: [
        .target(
            name: "HilingualPresentation",
            dependencies: [
                "HilingualCore",
                "HilingualDomain",
                "HilingualAds",
                "HilingualDesignSystem",
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "Kingfisher", package: "Kingfisher"),
                .product(name: "Lottie", package: "lottie-spm"),
                .product(name: "FirebaseCore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseRemoteConfig", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk")
            ],
            path: "Sources/Presentation",
            resources: [
                .process("Common/Resources/Lottie")
            ]
        )
    ]
)
