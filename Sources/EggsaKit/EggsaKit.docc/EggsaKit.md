# ``EggsaKit``

Exact constant expressions in Swift (π, √2, i) that reduce as you build them.

## Overview

`Double` says `0.1 + 0.2 != 0.3`. EggsaKit keeps values exact: every value is
stored in one canonical form, the way a fraction reduces `2/4` to `1/2`, so
`π + 2π` is `3π`, `√8` is `2·√2`, and `i · i` is `-1`.

Nothing is implemented yet: the types are being built live on the stream
*Result Builder Insanity* (Dec 2, 2026).
