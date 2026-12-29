// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "amansi_order_progress",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "amansi-order-progress", targets: ["amansi_order_progress"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "amansi_order_progress",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
