// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "amansi_calls",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "amansi-calls", targets: ["amansi_calls"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "amansi_calls",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
