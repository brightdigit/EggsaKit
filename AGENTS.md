# EggsaKit

Exact constant expressions in Swift (π, √2, i) that reduce as you build them,
with a result-builder DSL. `CLAUDE.md` is a symlink to this file.

The design comes from the handoff doc *Exact Constant Expressions in Swift*
(https://claude.ai/artifact/XzFmjTPSwMS7zmpjiodVx3). This file keeps the parts
that bind code in this repo; read the doc for the background and the options
that were rejected.

## Memory & Corrections Convention

Two files in `.agents/` are the source of truth for how to work in this repo.
Both are committed to git. `.claude` is a symlink to `.agents`, so the same
files are also at `.claude/agent-notes.md` and `.claude/memory/`.

- `.agents/agent-notes.md` is an append-only log of the maintainer's
  corrections and always/never directives.
- `.agents/memory/MEMORY.md` indexes the project memory store, with one file
  per fact in `.agents/memory/`.

Read both before doing any work. Append to them proactively: add a line to
`agent-notes.md` whenever you're corrected or given a standing directive, and
add a memory file and index entry whenever you learn a project fact worth
keeping. Never store project-scoped memories in a native or global memory
system (Claude Code's `~/.claude/projects/…/memory/`, Cursor memories and so
on) instead of the repo.

## Status

Written live on the stream *Result Builder Insanity* (Dec 2, 2026). Done:
`Rational` in lowest terms, the `Term`/`Value` normal form (like terms,
`i`, squarefree roots, √ of negatives), the `Sum`/`Product` builders, and
π and e as series. Next: division by a `Value`, `approximate(within:)` with
error budgets, and `FormulaError`.

`Stream/ExpectedResults.swift` holds the tests for each live-coding step. It
sits outside every target and every lint, format and header pass, because it
references types that don't exist yet. Move each block into
`Tests/EggsaKitTests/` once its types exist. Never add `Stream/` to a target.

## Design

**Goal.** A value never loses precision. It is reported exactly whenever it
reduces to a closed form, and otherwise can be approximated to any tolerance.
Converting to `Double` is only a final rounding step.

**Normal form: reduce like fractions.** Normalize at construction, so every
value has exactly one representation, the way `Rational(2, 4)` is `1/2`.
Then `==` and hashing are plain field comparisons and equality is decidable
inside the form.

```swift
protocol Atom: Constant, Hashable { … }               // Pi, Euler, ImaginaryUnit, SquareRoot, any ConvergentSeries
struct Term: Hashable { var atoms: [AnyAtom: Int] }  // π² · √2 -> [Pi(): 2, SquareRoot(2): 1]
struct Value { var terms: [Term: Rational] }         // never holds a zero coefficient
```

- **Add:** merge dictionaries, add coefficients, drop zeros. `π + 2π` is `3π`,
  and `√2 − √2` is `0`.
- **Multiply:** distribute, add exponents, collapse. `i · i` is `−1`, and
  `√2 · √2` is `2`.
- **sqrt:** factor out squares so the atom is squarefree. `√8` is `2·√2`.
- **Divide** by a rational is trivial. Dividing by something like `1 + √2`
  needs rationalizing with the conjugate. That's a known gap, not a bug.
- Atoms like π and e are independent, so `π + 1` never simplifies further.
  Anything outside the form (`sin(1)`) stays an opaque atom.

**Why not simplify everything:** Richardson's theorem makes zero-testing
undecidable once `sin`, `exp` and `abs` are allowed. Guarantee exactness inside
the normal form and honest approximation outside it; don't chase a full CAS.

**`Rational`:** backed by `Int` for now, always in lowest terms with a
positive denominator, with overflow-checked arithmetic that traps rather than
wraps. A `BigInt`-backed version comes later (Basel and Machin overflow `Int`
fast). Known edge cases to handle or test: comparing large fractions without
overflowing cross-products, and `Int.min` boundary pairs (`Rational(0, Int.min)`,
`Rational(Int.min, Int.min)`).

**Errors:** undefined operations (division by zero, `0^0`, log of zero) are
defined errors, never NaN or infinity. The plan is typed throws
(`throws(FormulaError)`); live code may use preconditions first.

## Result builders

This is the stream's hook, and the part neither KeynoteKit nor FCPKit uses:

- `buildPartialBlock(first:)` and `buildPartialBlock(accumulated:next:)` fold
  each line into a running `Value`, reducing as it goes.
- `buildExpression` overloads for `Int`, `Value` and `some Constant` (which covers `Rational` and every atom).
- `buildArray` for `for` loops, e.g. a partial Basel sum.
- `buildOptional` and `buildEither` for `if` and `if`/`else`.
- `buildFinalResult` returns a plain `Value`, so callers never see the
  builder's working type.

Two builders, `SumBuilder` and `ProductBuilder`, behind the `Sum { }` and
`Product { }` entry points. Callers only write `Sum` and `Product`, so a later
merge into one generic `ValueBuilder<Op>` with `typealias SumBuilder = …`
breaks nothing.

Later, not on stream: `approximate(within:)` with error budgets, π via
Machin's formula, `Series { Term; Tail }` where a missing `Tail` is a compile
error, and the `FormulaError` cases.

## Conventions

- Swift tools 6.4, Swift 6 language mode, plus the `ExistentialAny` and
  `InternalImportsByDefault` upcoming features (`Package.swift`).
- Pure Swift, no Foundation, so it builds on Linux, Windows, Android and Wasm.
- Explicit access control on every declaration (`internal` written out), and a
  doc comment on every public one. SwiftLint and swift-format run strict.
- Every source file starts with the MIT license header. `Scripts/header.sh`
  owns it, and it rewrites *any* leading comment block, so never start a file
  with a comment of your own. Put file notes after the header, attached to a
  declaration.
- Tests use Swift Testing (`import Testing`), not XCTest.

## Commands

```sh
make build        # swift build
make test         # swift test
make lint         # format, then swift-format, SwiftLint and the build (Scripts/lint.sh)
make format       # format only
make docs         # DocC archive in .build/docs (local only; CI doesn't build docs)
```

Lint tools are pinned in `mise.toml`; run `mise install` once.

## CI

`.github/workflows/EggsaKit.yml` runs on `pull_request` **only**, never on
`push`, so a PR's commits don't run twice. Don't add `push`,
`workflow_dispatch` or `delete` triggers.

- Every PR: Ubuntu (Swift 6.4), macOS (SwiftPM and iOS) and lint.
- PRs into `main` or a semver branch also run the full matrix: Apple platforms,
  Jammy, Wasm, Windows (windows-2022) and Android.

## Git

The local checkout uses a bare repo + worktree layout (`git trees`); follow the
`AGENTS.md` one level up from the worktree. Changes go to `main` through PRs
that the maintainer approves; never commit to `main` directly.

For streams, the `stream/<date>` branch holds only changes made live on stream.
Prep goes in a PR first.
