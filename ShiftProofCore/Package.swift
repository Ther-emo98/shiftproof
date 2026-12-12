// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ShiftProofCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ShiftProofCore", targets: ["ShiftProofCore"])
    ],
    targets: [
        .target(name: "ShiftProofCore"),
        .testTarget(name: "ShiftProofCoreTests", dependencies: ["ShiftProofCore"])
    ]
)
