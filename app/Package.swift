// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "companion",
    platforms: [.macOS(.v13)],
    targets: [.executableTarget(name: "companion", path: "Sources/companion")]
)
