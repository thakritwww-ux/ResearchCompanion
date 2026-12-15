// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "realsites",
    platforms: [.macOS(.v13)],
    targets: [.executableTarget(name: "realsites", path: "Sources/realsites")]
)
