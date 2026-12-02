// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "EggsaKit",
  products: [
    .library(name: "EggsaKit", targets: ["EggsaKit"])
  ],
  targets: [
    .target(name: "EggsaKit"),
    .testTarget(name: "EggsaKitTests", dependencies: ["EggsaKit"]),
  ]
)
