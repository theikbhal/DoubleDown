// swift-tools-version:5.9
import PackageDescription
let package = Package(
    name: "DoubleDown",
    platforms: [.macOS(.v14)],
    targets: [.executableTarget(name: "DoubleDown", path: "Sources/DoubleDown")]
)
