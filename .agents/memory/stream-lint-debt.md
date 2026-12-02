# Lint debt from the stream sketch

As of 2026-12-02, `make lint` fails on code committed live on stream (98c4739),
not on new work: `BuilderPlayground.swift` (long closure, wrapped `print`s),
capitalised `Sum`/`Product` functions, the `Pi` type name, `Value.pi/i/e`,
`Euler`/`BBPComponent` member order, and `Rational.rounded(_:)` complexity.
`mise` also fails to parse `mise.toml` on this machine.

**How to apply:** `make lint` runs the formatter first and rewraps
`BuilderPlayground.swift`, `Sum.swift` and `Product.swift`. Revert those with
`git checkout --` when they aren't part of your change, and only fix
violations in files you touched. Clean the debt up in its own PR.
