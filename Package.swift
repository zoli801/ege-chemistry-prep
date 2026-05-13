// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ChemEGETrainer",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "ChemEGETrainer",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "ChemEGETrainerTests",
            dependencies: ["ChemEGETrainer"]
        ),
    ],
    swiftLanguageModes: [.v5]
)
