// swift-tools-version: 6.0

// swiftlint:disable explicit_acl explicit_top_level_acl

import PackageDescription

// Swift 6 language mode already turns on strict concurrency and the other
// Swift 6 upcoming features; these two are the ones it leaves off.
let swiftSettings: [SwiftSetting] = [
  // SE-0335: Introduce existential `any`
  .enableUpcomingFeature("ExistentialAny"),
  // SE-0409: Access-level modifiers on import declarations
  .enableUpcomingFeature("InternalImportsByDefault"),
]

let package = Package(
  name: "EggsaKit",
  // Pure Swift with no Foundation, so it builds on Linux too. Nothing needs
  // a newer OS; these match the floors GrabKit and SimulatorServices use.
  platforms: [
    .macOS(.v13),
    .iOS(.v16),
    .watchOS(.v9),
    .tvOS(.v16),
    .visionOS(.v1),
    .macCatalyst(.v16),
  ],
  products: [
    .library(name: "EggsaKit", targets: ["EggsaKit"])
  ],
  targets: [
    .target(
      name: "EggsaKit",
      swiftSettings: swiftSettings
    ),
    .testTarget(
      name: "EggsaKitTests",
      dependencies: ["EggsaKit"],
      swiftSettings: swiftSettings
    ),
  ]
)

// swiftlint:enable explicit_acl explicit_top_level_acl
