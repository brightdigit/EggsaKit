# Int-backed Rational overflows exact series terms

`Rational` stores `Int` numerator and denominator (max about 9.2·10¹⁸). Exact
series terms outgrow that fast: Machin's 239⁹ at k = 4, BBP's combined
denominators near k = 13. This is about the exact fractions inside a series,
not about converting a result to `Int`, which works fine.

**How to apply:** until `Rational` is BigInt-backed, a multi-part series
(`Pi`) overrides `approximate(within:)` to sum each part separately with a
split error budget, and its exact `term(_:)` traps after a few k. Delete
those overrides when BigInt lands.

The open decision on how to fix this is in [[bigint-decision]] (`bigint-decision.md`).
