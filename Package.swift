// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ReverseScroll",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "ReverseScroll", targets: ["ReverseScroll"])
    ],
    targets: [
        .executableTarget(
            name: "ReverseScroll",
            path: "Sources/ReverseScroll"
        )
    ]
)
