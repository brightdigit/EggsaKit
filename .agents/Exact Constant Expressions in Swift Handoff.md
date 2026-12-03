# Exact Constant Expressions in Swift: Handoff

Nov 30, 2026 · @Leo Dion

## Summary

We designed a Swift type for variable-free constant expressions that never lose precision: every value can be approximated to any tolerance (as a complex number, real and imaginary parts), and reported exactly whenever it reduces to a closed form. The approach is exact real arithmetic with a canonical normal form, the same way a fraction type reduces `2/4` to `1/2`.

**Goals**

- Every formula evaluates to a rigorous approximation: a disc in the complex plane guaranteed to contain the true value.
- Converting to `Double`, `Decimal` or another numeric type is only a final rounding step.
- An exact value is returned when one exists (a rational, a Gaussian rational, or a short sum like `3π + 2√2`).
- π and similar constants are defined by series with proven error bounds.
- Undefined operations (divide by zero and similar) are defined errors, never NaN or infinity.

**Constraints**

- No variables, so every subtree is a closed constant that can be evaluated.
- Equality is only decidable inside the normal form; for opaque atoms the answer is "equal so far".
- The idea is also a candidate stream topic to showcase result builders (last section).

## Background: what already exists

The name for the idea is computable reals (exact real arithmetic): store a program that produces digits on demand, not the digits themselves. Four related options came up, from least to most powerful.

| Option | Exact for | Limit |
| --- | --- | --- |
| Rationals (`Fraction`, `BigRational`) | Anything a/b | Cannot hold √2 or π |
| Symbolic CAS (SymPy, Mathematica, Maxima, SymEngine) | Expression trees with simplification | Heavy; needs variables, solving, and so on |
| Computable reals (Haskell `CReal`, Android calculator `CR`) | Any constant, to any requested precision | Equality is undecidable |
| Interval / ball arithmetic (Arb, MPFI) | Not exact, but rigorous error bounds | Bounds only, no closed form |

Swift has no standard type for this. Options are `Decimal` (finite precision), a rational type over a big integer, wrapping a C library (GMP, MPFR, Arb, SymEngine), or building it. We chose to build it, because without variables the problem is much smaller than a full CAS: no solving, no calculus, just a tree of constants.

The decisive fact is Richardson's theorem. Deciding whether an expression equals zero is undecidable once functions like `sin`, `exp` and `abs` are allowed, so no design can simplify everything. The design therefore guarantees exactness inside a defined normal form and honest approximation outside it.

## Design: normal form and formula type

A formula is a closed expression tree whose leaves are exact rationals, `i`, or atoms. An atom is any constant that can approximate itself to a requested tolerance: π, e, or a series with a supplied tail bound.

```swift
struct Atom {
    let name: String
    let approximate: (Rational) -> Rational   // real value within epsilon
}

indirect enum Formula {
    case rational(Rational)
    case i
    case atom(Atom)
    case add(Formula, Formula)
    case mul(Formula, Formula)
    case neg(Formula)
    case inverse(Formula)   // division is mul + inverse
    // sqrt: Newton iteration, tolerance scaled by the derivative
}
```

**Reduce like fractions.** The final idea was to normalize at construction so every value has one canonical form, instead of storing arbitrary trees. A value is a sum of terms with rational coefficients, each term a product of irreducible atoms with integer exponents.

```swift
struct Term: Hashable { var atoms: [Atom: Int] }          // π² · √2 -> [.pi: 2, .sqrt(2): 1]
enum Atom: Hashable { case pi, i, e, sqrt(Int) }          // sqrt of a squarefree integer
struct Value { var terms: [Term: Rational] }              // never holds a zero coefficient
```

- **Add:** merge dictionaries, add coefficients, drop zeros. `π + 2π` becomes `3π`; `√2 - √2` becomes `0`.
- **Multiply:** distribute, add exponents, collapse. `π · π` becomes `π²`, `i · i` becomes `-1`, `√2 · √2` becomes `2`.
- **sqrt of a rational:** factor out squares so the atom is squarefree. `√8` becomes `2·√2`.
- **Divide:** by a rational is trivial; dividing by something like `1 + √2` needs rationalizing with the conjugate, the one case that takes real work.

Because the form is canonical, `==` is a dictionary comparison and is exactly decidable inside this domain. Atoms such as π and e are treated as independent, so `π + 1` never simplifies further. Anything outside the form (for example `sin(1)`) stays an opaque atom that can still be evaluated numerically.

Smart constructors do the reduction: constant folding, identities (`x + 0`, `x * 1`, `x - x`), perfect squares, and flattening and sorting n-ary sums and products, so `a + b` and `b + a` are the same tree.

## Evaluation: approximate and exact

Evaluation takes a tolerance and returns a disc in the complex plane with `radius <= epsilon`. Each operator splits the error budget among its children.

```swift
struct Approximation {
    var re: Rational, im: Rational
    var radius: Rational
    var modulusBound: Rational { abs(re) + abs(im) + radius }
}

extension Formula {
    func approximate(within eps: Rational) throws(FormulaError) -> Approximation { ... }
}
```

| Operator | Error budget |
| --- | --- |
| add / sub | each child gets `eps / 2` |
| mul | get rough sizes A and B first; `a` gets `eps / (2(B+1))`, `b` gets `eps / (2(A+1))` |
| inverse | refine until the disc is provably away from zero, then error is `2·radius / m²`; give up at a precision cap |
| sqrt, division | Newton iteration on a rational approximation, tolerance scaled by the derivative |

**No-argument variants.** `approximate()` defaults to a tolerance of 2⁻⁶⁴, tight enough that rounding the center gives a correct `Double`. `approximate(digits:)` and `double()` build on it. A progressive version that tightens until the relative error is small is better for values near zero, where an absolute 2⁻⁶⁴ means little.

**Exact and approximate are two views of one value.**

```swift
let f: Formula = 2 * .pi + .rational(1/3)
try f.approximate(within: 1e-30)   // rigorous disc around 6.616...
f.exactness                        // .inexact(because: .containsAtom("π"))
f.double()                         // (re: 6.6165..., im: 0.0), a final rounding step

let g: Formula = 1/3 + 1/6
g.exactness                        // .exact(1/2), folded at construction
```

**Fast layer on double pairs.** Because every subtree is closed, any node can first be evaluated to a box of two `Double` intervals (real, imaginary) with outward rounding (`nextDown` / `nextUp` on every operation). Boxes settle most comparisons cheaply: if the difference box excludes zero, the values are provably different. When a box still contains zero, escalate to arbitrary precision, and after a precision cap report "equal so far". A confirmed numeric match can also be used for identification: recognize `0.333…` as `1/3`, verify at high precision, then replace the tree with the exact leaf.

## Pi, series, limits and complex numbers

π has many expressions, and the same `Atom` interface can hold several of them. The trade-off is convergence speed against how easy the error bound is to prove.

| Formula | Notes |
| --- | --- |
| Leibniz | Simple alternating bound, painfully slow |
| Machin and Machin-like | Arctan sums; alternating-series bound (first omitted term); the default |
| Nilakantha | Alternating, faster than Leibniz |
| Basel | π²/6 = Σ1/n², then a square root |
| Wallis, Viète | Infinite products |
| Ramanujan, Chudnovsky | About 14 digits per term; bound is harder to state |
| BBP | Hex digits at a position without the earlier ones |
| Gauss-Legendre | Arithmetic-geometric mean, quadratic convergence |

The working choice is Machin's formula, π = 16·arctan(1/5) − 4·arctan(1/239). Each arctan(1/n) is an alternating series, so the error is at most the first omitted term. The error budget splits as `eps / 40` to each child (16·e₁ + 4·e₂ ≤ eps).

**Series and limits.** A series or limit becomes a new kind of atom with one requirement: it must carry a proof of how fast it converges. A general limit is a sequence plus a modulus of convergence.

```swift
struct Series {
    let term: (Int) -> Rational    // the k-th term
    let tail: (Int) -> Rational    // proven bound on |sum of terms after n|
}
// approximate(within: eps): add terms until tail(n) < eps
```

Tail bounds come from the first omitted term (alternating), a geometric ratio `term(n)·r/(1−r)`, or the integral test (Σ1/n² has tail at most 1/n). A series without a supplied bound is rejected, not guessed, because convergence is undecidable in general.

**Exact when recognized.** A small table turns known series into canonical atoms: geometric `Σ a·rᵏ` becomes `a/(1−r)`, telescoping sums collapse to a rational, Σ1/n² becomes π²/6, Σ1/k! becomes e. Unrecognized series stay opaque with `approximate` only. Numeric identification (continued fractions, PSLQ against 1, π, π², e, √2) can propose a match, which is verified at high precision before replacing the series. Acceleration techniques (Euler transform, Aitken, Richardson) give estimates, so use them only where a new tail can be proven.

**Complex numbers** are a pair of reals, with `i` as an atom in the normal form. The error is √(eᵣ² + eᵢ²), so giving each part `eps / 2` is safe. Euler's identity gives another route to π (π = Im ln(−1)), and Machin-like formulas come from Gaussian integers: arctan(1/n) is the argument of `n + i`.

## Simplification and equality

Simplification is partial by necessity (Richardson's theorem), so the design layers cheap, sound techniques and accepts that some equal expressions stay unrecognized.

1. **Smart constructors.** Fold and reduce at construction, so the evaluator only sees what is left.
2. **Combine like terms.** The sum-of-terms normal form does this automatically, including `π · π` to `π²`.
3. **Canonical forms in restricted domains.** Rationals plus roots (algebraic numbers) have a true canonical form, which makes equality decidable there. This breaks once π or e are mixed in freely.
4. **Rewrite rules for known identities.** Examples: `sin(π) → 0`, `e^(ln x) → x`, `sin²x + cos²x → 1`. Apply from a table until nothing changes, and watch for loops and domain issues (`√(x²) = |x|`).
5. **Numeric fallback.** Compare approximations at rising precision. Different means proven different; agreeing to 1000 digits means probably equal, never proven.

Recommended order: smart constructors and like-term combining first (a few hundred lines of Swift), with the numeric layer as the equality and identification backstop.

Two cautions. Atoms like π and e are treated as independent, which is correct as far as anyone knows but is not proven for all combinations. And rationalizing denominators such as `1/(1 + √2)` is the one normal-form operation that needs real algorithmic work.

## Errors and the Exactness result

"Not exact" and "undefined" are different questions. `2π` is a valid formula that is simply not exact, so `exactness` returns a result that says why. Undefined operations throw, ideally at construction, so an invalid formula never exists and no NaN or infinity can appear.

```swift
enum FormulaError: Error, Equatable {
    // construction
    case divisionByZero
    case zeroToZero
    case zeroToNegativePower
    case logOfZero
    case invalidArgument(String)
    case missingConvergenceBound(String)
    // evaluation only
    case possiblyZero
    case precisionLimitReached(bits: Int)
}

enum Exactness {
    case exact(GaussianRational)
    case inexact(because: Reason)
    enum Reason { case containsAtom(String), containsSeries(String), containsFunction(String) }
}
```

Construction uses typed throws (`throws(FormulaError)`), for example `Formula.divide(_:_:)` calls a throwing `inverse`. Evaluation, `approximate(within:)`, can only throw the two evaluation errors, so a `catch` is exhaustive in Swift 6.

| Error | When | Example that triggers it |
| --- | --- | --- |
| `divisionByZero` | Construction | `divide(1, 0)`, `divide(1, .pi - .pi)` (folds to 0) |
| `zeroToZero` | Construction | `pow(0, 0)` |
| `zeroToNegativePower` | Construction | `pow(0, -2)` |
| `logOfZero` | Construction | `log(.pi - .pi)` |
| `invalidArgument` | Construction | `root(8, degree: 0)` |
| `missingConvergenceBound` | Construction | a harmonic series supplied with `tail: nil` |
| `possiblyZero` | Evaluation | `1 / (sin(1)² + cos(1)² − 1)`: exactly 0, but opaque atoms hide it |
| `precisionLimitReached` | Evaluation | `approximate(within: 1/2^100000)` when the cap is 4096 bits |

`possiblyZero` is deliberately worded: the denominator might be exactly zero or just tiny (10⁻⁵⁰⁰⁰), and no finite precision can tell which. Ideas not yet built: `resourceLimit` (time or memory budget) and `branchAmbiguity` (sqrt or log on a branch cut without a defined convention).

```swift
do {
    let r = try f.approximate()
} catch .possiblyZero {
    // "undefined or too close to zero to tell"
} catch .precisionLimitReached(let bits) {
    // "couldn't reach requested precision (\(bits) bits)"
}
```

## Stream idea: showcasing result builders

The result builder angle was raised at the end of the conversation, so everything in this section is a proposal that was not yet designed. The fit is natural: formulas are trees of sums and products, which is what result builders assemble well, and the normal form means the builder can reduce as it builds.

**Candidate DSL surfaces (sketches)**

```swift
// 1. Sums and products from a builder block
let f = Sum {
    Rational(1, 3)
    Product { 2; Pi() }
    SquareRoot(8)          // reduces to 2·√2 at construction
}

// 2. A series with its convergence proof as part of the declaration
let s = Series("basel") {
    Term { k in 1 / Rational(k * k) }
    Tail { n in 1 / Rational(n) }     // missing Tail is a compile or construction error
}
```

Builder features worth showing on stream: `buildBlock` for sums, `buildOptional` and `buildEither` for conditional terms, `buildArray` for `for` loops (for example summing a few terms by hand), and `buildExpression` to lift literals into `Formula`. A builder that requires a `Tail` is a good demo of using the type system to make an invalid series unrepresentable, which matches the `missingConvergenceBound` error.

**Possible segment outline**

1. The problem: `0.1 + 0.2` in `Double`, and why exactness matters.
2. A small `Rational` and the idea of a canonical form, like `2/4` to `1/2`.
3. Atoms and the sum-of-terms normal form; `π + 2π` becomes `3π`.
4. `approximate(within:)` and the error-budget rules; π via Machin's formula.
5. Result builders: wrap the tree in a `Sum { }` DSL and show reduction as it builds.
6. Errors: divide by zero at construction, `possiblyZero` at evaluation.
7. Wrap-up: what the design cannot decide, and where to take it next.

A live-coding path that works for a stream: start with `Rational` and add/multiply (steps 1 to 3 need no arbitrary precision), then add `approximate` for π, then layer the DSL on top.

## Open questions and next steps

Offered during the conversation but not yet written:

- [ ] Full `sqrt`, `log` and `pow` constructors with their error rules (including branch conventions for complex values)
- [ ] `arctanInverse` and the `Rational` operators, so the evaluator compiles end to end
- [ ] Multiply and squarefree-sqrt functions for the normal form
- [ ] The `a + b·√n` / `a + b·π` exact forms as a first-class type
- [ ] A recognizer table for geometric and telescoping series
- [ ] Outward-rounding `Interval` and `ComplexBox` types, tested
- [ ] Check the Swift Package Index for existing BigInt and arbitrary-precision packages (a BigInt-backed `Rational` is needed either way); not yet checked

Decisions to make:

- Build the evaluator in pure Swift, or wrap Arb or SymEngine through C interop for the arbitrary-precision layer.
- Which set of atoms is in the normal form by default (π, i, e, squarefree roots) and how opaque functions like `sin` are represented.
- Precision cap for `precisionLimitReached`, and whether `approximate()` should default to absolute or relative error.
- Whether the DSL should be a stream-only demo or part of a published package.
