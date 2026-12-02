# EggsaktKit

Exact constant expressions in Swift (π, √2, i) that reduce as you build them, with a result-builder DSL.

`Double` says `0.1 + 0.2 != 0.3`. EggsaktKit keeps values exact: every value is
stored in one canonical form, the way a fraction reduces `2/4` to `1/2`, so
`π + 2π` is `3π`, `√8` is `2·√2`, and `i · i` is `-1`.

> **Status:** early. Built live on the stream *Result Builder Insanity*
> (Dec 2, 2026). Today only `Rational` exists; `Atom`, `Value` and the
> `Sum { }` / `Product { }` builders come next.

## Requirements

Swift 6.0 or later.

## Install

```swift
.package(url: "https://github.com/brightdigit/EggsaktKit.git", branch: "main")
```

## Rational

```swift
import EggsaktKit

Rational(2, 4)                      // 1/2
Rational(1, 3) + Rational(1, 6)     // 1/2
Rational(2, 3) * Rational(3, 4)     // 1/2
```

`Rational` is backed by `Int` and traps on overflow rather than wrapping.
`BigInt` support is planned.

## License

MIT. See [LICENSE](LICENSE).
