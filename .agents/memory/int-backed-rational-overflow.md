# Int-backed Rational overflows exact series terms

`Rational` (to be renamed `Fraction`) stores `Int` numerator and denominator
(max about 9.2·10¹⁸). Exact series terms outgrow that fast: Machin's 239⁹ at
k = 4, `(2k+1)!` at k = 10, BBP's combined denominators near k = 13.

**Decided Dec 3, 2026 (no BigInt):** the series engine evaluates each term as
`Dyadic` bounds, never as one exact fraction, so evaluation can't overflow.
Exact construction that would overflow (`2^64`, `(1+√2)^50`) stays symbolic
instead of trapping ("defer whenever there's doubt").

**How to apply:** until that lands, `Pi` overrides `approximate(within:)` to
sum each part separately, and its exact `term(_:)` traps after a few k. Delete
those overrides when term evaluation moves to bounds. See [[bigint-decision]].
