// swift-tools-version:5.3

import Foundation
import PackageDescription

var sources = ["src/parser.c"]
if FileManager.default.fileExists(atPath: "src/scanner.c") {
    sources.append("src/scanner.c")
}

let package = Package(
    name: "TreeSitterCtrl",
    products: [
        .library(name: "TreeSitterCtrl", targets: ["TreeSitterCtrl"]),
    ],
    dependencies: [
        .package(name: "SwiftTreeSitter", url: "https://github.com/tree-sitter/swift-tree-sitter", from: "0.9.0"),
    ],
    targets: [
        .target(
            name: "TreeSitterCtrl",
            dependencies: [],
            path: ".",
            sources: sources,
            resources: [
                .copy("queries")
            ],
            publicHeadersPath: "bindings/swift",
            cSettings: [.headerSearchPath("src")]
        ),
        .testTarget(
            name: "TreeSitterCtrlTests",
            dependencies: [
                "SwiftTreeSitter",
                "TreeSitterCtrl",
            ],
            path: "bindings/swift/TreeSitterCtrlTests"
        )
    ],
    cLanguageStandard: .c11
)
