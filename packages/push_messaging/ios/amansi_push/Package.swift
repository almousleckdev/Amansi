// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "amansi_push",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "amansi-push", targets: ["amansi_push"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "amansi_push",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
