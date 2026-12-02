# A constant's series choice never affects equality

Decided 2026-12-02 on stream. A constant with several known series takes an
enum saying which one to compute with, e.g. `Pi(.machin)` or `Pi(.bbp)`.
The choice only matters when approximating: `==` returns true and
`hash(into:)` hashes nothing, so every `Pi` is one atom in the normal form.

**How to apply:** any new multi-series constant (ln 2, ζ(3), Catalan) follows
the same pattern: a nested `Series` enum in its own `Type+Series.swift`, plus
a custom `==` and `hash(into:)` that ignore it. When two such atoms merge in a
term, whichever was stored first decides the series.
