# EggsaKit

[![SwiftPM](https://img.shields.io/badge/SPM-Linux%20%7C%20iOS%20%7C%20macOS%20%7C%20watchOS%20%7C%20tvOS%20%7C%20visionOS-success?logo=swift)](https://swift.org)
[![Swift Versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbrightdigit%2FEggsaKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/brightdigit/EggsaKit)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbrightdigit%2FEggsaKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/brightdigit/EggsaKit)
[![License](https://img.shields.io/github/license/brightdigit/EggsaKit)](LICENSE)
[![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/brightdigit/EggsaKit/EggsaKit.yml?label=actions&logo=github)](https://github.com/brightdigit/EggsaKit/actions)
[![Documentation](https://img.shields.io/badge/docc-read_documentation-blue)](https://swiftpackageindex.com/brightdigit/EggsaKit/documentation)

Exact constant expressions in Swift (π, √2, i) that reduce as you build them, with a result-builder DSL.

`Double` says `0.1 + 0.2 != 0.3`. EggsaKit keeps values exact: every value is
stored in one canonical form, the way a fraction reduces `2/4` to `1/2`, so
`π + 2π` is `3π`, `√8` is `2·√2`, and `i · i` is `-1`.

> **Status:** early. Built live on the stream *Result Builder Insanity*
> (Dec 2, 2026). Today only `Rational` exists; `Atom`, `Value` and the
> `Sum { }` / `Product { }` builders come next.

## Requirements

Swift 6.4 or later. macOS 13, iOS 16, watchOS 9, tvOS 16, visionOS 1,
Mac Catalyst 16, or Linux.

## Install

```swift
.package(url: "https://github.com/brightdigit/EggsaKit.git", branch: "main")
```

## Rational

```swift
import EggsaKit

Rational(2, 4)                      // 1/2
Rational(1, 3) + Rational(1, 6)     // 1/2
Rational(2, 3) * Rational(3, 4)     // 1/2
```

`Rational` is backed by `Int` and traps on overflow rather than wrapping.
`BigInt` support is planned.

## Development

```sh
make build        # swift build
make test         # swift test
make lint         # format, then swift-format, SwiftLint and the build
make docs         # DocC archive in .build/docs
```

Lint tools are pinned in `mise.toml`; run `mise install` once. `Stream/` holds
tests for upcoming steps and is outside every target and lint pass.

## License

MIT. See [LICENSE](LICENSE).
