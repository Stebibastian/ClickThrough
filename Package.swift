// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ClickThrough",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ClickThrough",
            path: "Sources/ClickThrough"
        )
    ]
)
