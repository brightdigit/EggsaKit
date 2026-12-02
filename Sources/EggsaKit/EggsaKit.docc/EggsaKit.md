# ``EggsaKit``

Exact constant expressions in Swift (π, √2, i) that reduce as you build them.

## Overview

`Double` says `0.1 + 0.2 != 0.3`. EggsaKit keeps values exact: every value is
stored in one canonical form, the way a fraction reduces `2/4` to `1/2`.

Today the package has ``Rational``, the canonical-form fraction the rest of
EggsaKit builds on.

```swift
import EggsaKit

Rational(2, 4)                      // 1/2
Rational(1, 3) + Rational(1, 6)     // 1/2
Rational(2, 3) * Rational(3, 4)     // 1/2
```

## Topics

### Exact Numbers

- ``Rational``
