# EggsaKit: Objectives and Design Decisions

Dec 3, 2026 · @Leo Dion

**Status: agreed.** Settled in a design interview on Dec 2–3, 2026, after the
*Result Builder Insanity* stream. It supersedes the matching parts of
*Exact Constant Expressions in Swift Handoff.md* and resolves the BigInt
decision (`.agents/memory/bigint-decision.md`). Q-numbers refer to the
interview questions and are kept so later changes can cite them.

## Objectives

| # | Decision |
| --- | --- |
| Q1 | EggsaKit is a **real published package** people depend on. The stream is its origin story and development log. |
| Q2 | Primary users: **app developers who need correct math display** (calculators, education apps showing `2√2`, not `2.828…`) and **developers learning result builders**. The DSL is a product feature, not a demo. |
| Q3 | The promise is an **exact symbolic value plus a provably correctly rounded `Double`/`Float`/`Int`**. Arbitrary digits (50 digits of π) is a non-goal. No BigInt in v1. |

## Core types

| # | Decision |
| --- | --- |
| Q19 | **`Value` is the protocol**, like SwiftUI's `View` (today's `Constant` is renamed). Users conform their own constants (`struct GoldenRatio: Value`) and APIs take `some Value`. |
| Q19 | The concrete normal form is **`Expression`** (today's `struct Value` is renamed). |
| Q20 | **`Fraction`** is the only number primitive (today's `Rational` is renamed and merged). Its `init(_:_:)` and `Value` conformance are public; its arithmetic is `internal`. It is `Expression`'s coefficient type. Formatters read coefficients as a numerator/denominator pair. |
| Q12 | Builders: `Sum { }` and `Product { }`. They share everything except the identity (0 or 1) and the fold (`+` or `*`). Merging them into one generic builder is an optional refactor. |
| Q14 | **Functions are not atoms.** A `Function` applied to an argument produces an `Application` atom: `√2` is `Power(½)` applied to 2, `sin(π/6)` is a sine applied to `π/6`. The only atoms that aren't applications are base constants: π, e, `i` and series. |

### `Function`

```swift
protocol Function: Hashable, Sendable {
  /// Exact simplification at construction; nil keeps it symbolic.
  func reduce(_ argument: Expression) -> Expression?
  /// Optional hook asked by Term multiplication before exponents combine.
  func multiply(_ a: Expression, _ b: Expression) -> Expression?
}
struct Application<F: Function>: Atom { let function: F; let argument: Expression }
```

| # | Decision |
| --- | --- |
| Q6 | Function arguments are **any `Value`**. A function that doesn't reduce stays symbolic (`sin(π/6)`) and is evaluated numerically. A table of exact special values (`sin(π/6) = 1/2`) is a **stretch goal that needs its own design first**. |
| Q14 | Multiplication rules live in an optional hook on `Function`, so `Term` knows nothing about specific functions. |
| Q16 | **`Power` is one function with a `Value` exponent.** x⁻¹ is the reciprocal, x^(1/n) a root, `π^π` and `2^√2` general powers. `sqrt` and `1/x` are spellings of it. Same base adds exponents (`√2·√2 = 2`, `(π+1)⁻¹·(π+1) = 1`). Same exponent multiplies bases only for non-negative real bases. |
| Q17 | **Principal branch everywhere**: `x^y = exp(y · log x)`, `log` with imaginary part in (−π, π]. `(−8)^(1/3)` is `1 + √3·i`. |
| Q18 | An `Expression` is always **one** value. Multi-valued functions return the principal value by default. Finite families are listed by `roots(of:degree:) -> [Expression]` (which gives the real −2 for ∛−8). Infinite families take `branch: k` through a `MultiValuedFunction` refinement. |
| Q22 | **Trig and hyperbolic functions reduce to `exp`**: `sin x = (eⁱˣ − e⁻ⁱˣ)/2i`, with `exp(a)·exp(b) = exp(a+b)` as `exp`'s multiplication hook. `sin² + cos² = 1`, double-angle and sum-of-angle identities then hold by reduction. Formatters turn the exp form back into `sin`/`cos` for display. |
| Q22 | An **overridable rule table** (library- or user-supplied identities, e.g. for `log`/`exp`) is a requirement for later. Design it before building it. |
| — | Every function evaluates through the `exp` and `log` series (roots are `exp(log x / n)`). Newton iteration is at most a later speed-up, not part of the model. |

v1 built-ins (Q5): π, e, `exp`, `log`, plus `sin`, `cos`, `arctan`, `sinh`,
`cosh` and `Power` built on them. Everything else (`tan`, other inverse trig,
γ, ζ(3)) is user-buildable and can ship in v1.x.

## Series

`Series` is the protocol (today's `ConvergentSeries`, renamed because
`.divergent()` now exists). Built-ins are types that conform. The DSL struct
**`Summation { k in … }`** is one conforming type for inline series (Q29, Q30).
The DSL is in v1 (Q4, Q25).

### Required

| Member | Meaning |
| --- | --- |
| `func term(_ k: Int) -> Expression` | The k-th piece to add, exactly, for k = 0, 1, 2, …. Never a bare `Fraction` (Q13). |

### Optional requirements, each with a default

| Member | Default | Override to… |
| --- | --- | --- |
| `associatedtype Tail: TailBound` / `var tail: Tail` | `NoTail`: add terms until the target type stops changing; best effort, not proven | give a proven bound on everything after term n |
| `associatedtype Identity` | `Self`: every instance of the type is the same atom | name another constant's type, so a different formula for π equals `Pi()` |
| `var isDivergent: Bool` | `false` | `true`: the value becomes `.undefined(.divergent)` |
| `func knownValue<T: BinaryFloatingPoint>(as: T.Type) -> T?` | `nil` | return a known answer for a type, skipping the sum |
| `var description: String` | the type name | display text (`"π"`, `"ζ(3)"`) |

### Modifiers (protocol extensions; the outermost wins)

| Modifier | Use when |
| --- | --- |
| `.tail(.alternating)` | signs alternate and sizes shrink: Leibniz, `sin`, `arctan`. Bound = \|term(n+1)\|. |
| `.tail(.ratio(r))` | each term is at most r × the previous: e, geometric, `exp`. Bound = \|term(n+1)\| / (1 − r). |
| `.tail { n in … }` | any other proven bound, e.g. Basel's `1/(n+1)` |
| `.computing(Pi.self)` | this formula is another way to compute an existing constant (Q26) |
| `.divergent()` | the sum never settles (harmonic) |
| `.value(_:for:)` | supply a known answer for one target type, e.g. Basel's `Double` |
| `.named(_:)` | display text |

### Rules

- **`TailBound` is a protocol** (Q31), SwiftUI-style: `.alternating` and
  `.ratio(r)` are static members on built-in conformers, and users or other
  packages add patterns such as `.pSeries(p)`. A tail receives the series, so
  `.alternating` reads `term(n+1)` itself.
- **A tail is an `Expression`** (Q15): an upper bound on the absolute size of
  everything after term n. The engine only needs a coarse upper bound of it,
  never one that is too small. A series' tail must never contain that series.
- **"Next term" is not a safe default tail.** It's too small for slow series
  (Basel: next term 0.0625, true leftover 0.28) and calls divergent series
  finite. So is "stop when the value stops changing" (Basel in `Double` stalls
  about 8 digits early). That's why it is only the best-effort default.
- **Identity is a type, never a string** (Q26). Series sharing an identity are
  one atom (`ramanujanPi + Pi()` is `2π`). A `Summation` with no `.computing`
  is identified by instance. Debug builds assert that series sharing an
  identity have overlapping bounds.
- **Proven vs best effort** (Q28): one conversion API. A result is proven only
  when every series it uses declares a tail or a known value. `isProven`
  reports it.
- Debug builds spot-check a declared `.alternating` or `.ratio` pattern
  against the first terms.

## Reduction and evaluation

| # | Decision |
| --- | --- |
| Q33, Q34 | **Defer whenever there's doubt.** Construction only does cheap tidying that never grows numbers: combine like terms, `i·i → −1`, squarefree roots, add exponents on the same base, `x + 0`/`x · 1`/`x − x`/`0 · x`, lowest terms, trig to `exp`, undefined spreads. **Deferred:** integer powers (`2^64`, `(1+√2)^50` stay `Power`), products of sums, and any step whose coefficient would overflow `Int`. |
| Q34 | Deferred work happens only when needed: conversion and `compare` use **bounds** (nothing is multiplied out exactly); formatting shows the expression as built; `==` and hashing expand to the full normal form. |
| Q15 | **The target type decides precision.** No public tolerance or digits parameter. The engine asks for more bits until the bounds fit one rounding cell of the target type. |
| Q32 | Series terms are evaluated **as bounds** (`Dyadic` intervals, rounded outward), never multiplied out as exact fractions, so evaluation never overflows. This only happens at conversion, `compare`, possibly-zero checks and debug spot checks. |

## Errors, conversion, equality

| # | Decision |
| --- | --- |
| Q21 | **Construction never fails.** Undefined results are named values: `Expression.undefined(.divisionByZero)`, `.zeroToZero`, `.divergent`, `.overflow`, and so on. They spread through arithmetic. `x.isDefined` checks; `try x.validated()` returns `x` or throws the reason. Nothing becomes NaN or infinity. |
| Q9, Q10 | Conversions copy the standard library's names and rounding rules but **always throw** and **always say which promise they make**: `try Double(approximating: v)` (nearest-even), `try Double(approximating: v, rounding: .down)`, `try Int(approximating: v, rounding: .towardZero)` (integers must name a rule), `try Int(exactly: v)`. There is **no unlabeled init**. Errors include `notReal`, `notExact`, `outOfRange`, `possiblyZero`, `precisionLimitReached`. |
| Q22, Q35 | **`==` and hashing use the normal form** when both sides expand within `Int`. If either side can't, they compare the tidied expressions as written, and bounds prove "different". The one documented limit: two different-looking, secretly equal huge expressions can compare `false`. A BigInt-backed `Fraction` would fix it without an API change. |
| Q23 | **No `Comparable` for now.** `try a.compare(to: b)` returns less/equal/greater and throws for complex, undefined or undecidable cases. Revisit later. |

## Output

| # | Decision |
| --- | --- |
| Q11 | A **formatter protocol**, with the existing Unicode output as its first conformer. LaTeX, SwiftUI and others plug in later; platform-specific ones live outside the core. Formatters walk a public read-only view of the normal form, show the as-built or reduced form, and turn `exp` forms back into trig. |

## Release bar for 1.0 (Q25)

1. Everything above is implemented.
2. Public API pass: everything a user touches is `public` and documented in
   DocC. `Dyadic`, `Interval`, `ComplexBox`, `RoundingCell` and the reduction
   internals stay `internal`.
3. Tests: the chat-expression suite, plus `sin² + cos² = 1`,
   `1/(1+√2) = √2 − 1`, `(−8)^(1/3)` principal, `π^π` to a proven `Double`,
   and every undefined case.
4. `make lint` is clean, which clears the stream lint debt.
5. 0.x tags per milestone, so early adopters can try it before the API freezes.

**Not required for 1.0:** LaTeX and SwiftUI formatters, the rule table, the
exact special-value table, `Comparable`, BigInt.

## Order of work

1. Land the uncommitted bounds and rounding work from `stream-2026-12-02`
   (`Dyadic`, `Interval`, `ComplexBox`, `RoundingCell`, the `*+Bounds` files;
   20 tests passing) as the base (Q24).
2. Renames: `Constant` → `Value`, `Value` → `Expression`, `Rational` →
   `Fraction`, `ConvergentSeries` → `Series`; `init(_:rounding:)` →
   `init(approximating:rounding:)`.
3. `Function`, `Application` and `Power`, with division and roots.
4. `Series` requirements and modifiers, `TailBound`, `Summation`.
5. `exp`/`log` series and trig through `exp`.
6. Undefined values, deferred reduction, equality fallback, `compare`.
7. Formatter protocol and the public-API pass.
