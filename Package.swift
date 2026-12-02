// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "EggsaktKit",
  products: [
    .library(name: "EggsaktKit", targets: ["EggsaktKit"])
  ],
  targets: [
    .target(name: "EggsaktKit"),
    .testTarget(name: "EggsaktKitTests", dependencies: ["EggsaktKit"]),
  ]
)
