# EggsaKit: Do We Need BigInt? (Handoff)

Dec 2, 2026 · @Leo Dion

**Status: resolved Dec 3, 2026: no BigInt in v1.** See *Objectives and Design Decisions.md* (Q3, Q32, Q35). A correctly rounded `Double`/`Float`/`Int` is the goal; series terms are evaluated as `Dyadic` bounds so they never overflow; exact arithmetic that would overflow stays symbolic; `==` falls back to structural comparison for huge values. BigInt-backed `Fraction` stays the drop-in upgrade if that fallback ever matters. The analysis below is kept for history.

**Original status: open, deferred.** Live doc: https://claude.ai/artifact/N8ed9y4hhuG5HdgnXEmz7k (this file is a snapshot; update both or note which is current).

## Summary

We don't need BigInt unless EggsaKit must give more than about 18 digits. Fixed-point `Int` arithmetic gives every constant to full `Double` precision, with a proven error bound and no dependency. We deferred the decision during the *Result Builder Insanity* stream.

**The one question that settles it:** is "approximate to any tolerance" (50 or 1,000 digits of π) a real goal, or is a guaranteed-correct `Double` or `Int` enough?

- **A correct `Double` is enough:** switch `approximate(within:)` to fixed-point `Int`. No BigInt.
- **Any number of digits:** adopt BigInt behind `Rational`. The best fit is the [attaswift/BigInt](https://github.com/attaswift/BigInt) package.

## The problem

`Rational` stores its numerator and denominator as `Int`, which tops out at about 9.2·10¹⁸. The exact fractions that add up to a constant quickly outgrow that, even though the constant itself is small.

**One term too big.** Machin's formula, π = 16·arctan(1/5) − 4·arctan(1/239), adds terms like these:

| k | arctan(1/239) term | Denominator |
| --- | --- | --- |
| 0 | 1/239 | 239 |
| 1 | −1/(3·239³) | about 4.1·10⁷ |
| 4 | 1/(9·239⁹) | about 2.3·10²², roughly 2,500 times the `Int` maximum |

The k = 4 term can't be built as a `Rational`, so Swift traps on the overflow. A full-precision π needs about 12 terms. BBP hits the same wall: its combined denominators pass 10²² by k = 13.

**A running total too big.** Adding fractions exactly makes denominators grow faster than any single term does. The exact Basel partial sum Σ 1/k² overflows `Int` past n ≈ 20.

**Converting the result is not the problem.** `Int(Pi())` and `Double(Pi())` work. The overflow happens while building the exact fractions on the way to the answer.

## Where the code stands

Today every approximation is summed in `Double`. That never overflows, but it isn't exact, and π comes out one ulp off (3.141592653589794). These pieces exist only to work around the `Int` limit:

| File | Workaround | Remove when |
| --- | --- | --- |
| `ConvergentSeries+Approximation.swift` | Sums terms as `Double`; a `precondition` stops after 100,000 terms | Fixed point or BigInt replaces it; the cap becomes `precisionLimitReached` |
| `Pi.swift` | `approximate(within:)` sums each part separately with a split error budget; `term(_:)` traps after a few k | The term-by-term default works |
| `BBPComponent.swift` | Splits BBP into four separately summed series | Same as `Pi.swift` |
| `Value.swift` | Stand-in `Value` approximates to 10⁻¹⁶ as soon as it's built, so slow series like Leibniz can't be offered | Approximation happens only when asked for |

The project memory note `.agents/memory/int-backed-rational-overflow.md` records the same workaround.

## Options

Only fixed-point `Int` avoids a dependency and works on every platform the package supports today.

| Option | Precision | Exact sums | Cost | Catch |
| --- | --- | --- | --- | --- |
| Fixed-point `Int` | About 18 digits, with a proven bound | No: a scaled integer plus an error bound | Small; rewrite `approximate(within:)` | Stops at about 18 digits |
| `Int128` (Swift 6 standard library) | About 38 digits | Only briefly; denominators still outgrow it | Small | Needs macOS 15 / iOS 18; the package supports macOS 13 / iOS 16 |
| [attaswift/BigInt](https://github.com/attaswift/BigInt) | Unlimited | Yes | A package dependency | Pure Swift with no Foundation, so it builds on every platform; check maintenance and Wasm before adopting |
| Our own BigInt | Unlimited | Yes | Large; a stream on its own | Multiplication and division performance takes real work |

**How fixed point works.** Scale each term to an integer, such as ⌊2⁶⁰·term⌋, and add those as plain `Int`s. Each truncation is off by at most 1, so n terms are off by at most n/2⁶⁰. For Machin, with 16·12 + 4·3 truncations, that's about 2·10⁻¹⁶, under one `Double` ulp at π (4.4·10⁻¹⁶). That margin is tight: guaranteeing correct rounding in the last bit may need a few extra bits, from a two-word sum or `Int128` where it's available. swift-numerics has no BigInt, so it isn't an option.

## Recommendation

Start with fixed-point `Int` either way. It removes the `Double` sums and the term cap, and makes `Double` and `Int` conversions provably correct. It's also the fast first stage a BigInt version would keep.

| Answer to the open question | Then |
| --- | --- |
| A correct `Double` or `Int` is enough | Fixed-point `Int` only. Change CLAUDE.md's "BigInt-backed version comes later" to "BigInt only if we need more than about 18 digits". |
| Any number of digits | Fixed point first, then attaswift/BigInt behind `Rational` and the fixed-point scale. Delete the split-sum overrides in `Pi` and `BBPComponent`. |
| Not sure yet | Fixed point now; BigInt stays deferred with nothing lost. |

## Next steps

- [ ] Decide: is a guaranteed `Double` or `Int` enough, or is any number of digits a goal?
- [ ] Rewrite `ConvergentSeries.approximate(within:)` as a fixed-point `Int` sum with a proven error bound
- [ ] Turn the 100,000-term `precondition` into `FormulaError.precisionLimitReached`
- [ ] Approximate a `Value` only when asked, so slow series like Leibniz can join `Pi.Series`
- [ ] If going beyond about 18 digits, check attaswift/BigInt's maintenance and Wasm support, then put it behind `Rational`
- [ ] Update CLAUDE.md's `Rational` paragraph to match the decision

Related: the design handoff *Exact Constant Expressions in Swift*, and in the repo `.agents/memory/int-backed-rational-overflow.md` and `.agents/memory/series-choice-is-computation-only.md`.
