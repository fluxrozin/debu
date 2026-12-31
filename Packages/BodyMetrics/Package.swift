// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BodyMetrics",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "BodyMetrics", targets: ["BodyMetrics"])
    ],
    targets: [
        .target(name: "BodyMetrics"),
        .testTarget(name: "BodyMetricsTests", dependencies: ["BodyMetrics"]),
    ]
)
