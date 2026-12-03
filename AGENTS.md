# EggsaKit

Exact constant expressions in Swift (π, √2, i) that tidy as you build them and
round provably at the end, with a result-builder DSL. `CLAUDE.md` is a symlink to this file.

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
`Rational` in lowest terms, the `Term`/`Value` normal form (like terms, `i`,
squarefree roots, √ of negatives), the `Sum`/`Product` builders, π and e as
series, and conversions to `Double`/`Float`/`Int` through proven bounds
(`Dyadic`, `Interval`, `ComplexBox`, `RoundingCell`). Next: the renames and
milestones in the design doc's "Order of work".

`Stream/ExpectedResults.swift` holds the tests for each live-coding step. It
sits outside every target and every lint, format and header pass, because it
references types that don't exist yet. Move each block into
`Tests/EggsaKitTests/` once its types exist. Never add `Stream/` to a target.

## Design

**Read `.agents/Objectives and Design Decisions.md` before changing any API.**
It records the agreed v1 design (Dec 3, 2026) and supersedes the handoff doc
where they differ. The code still uses the stream names; the doc's "Order of
work" lists the renames and milestones. The rules that bind every change:

- **Promise:** an exact symbolic value plus a provably correctly rounded
  `Double`/`Float`/`Int`. Arbitrary digits and BigInt are non-goals for v1.
- **Names (target):** `Value` is the protocol (today's `Constant`),
  `Expression` the normal form (today's `struct Value`), `Fraction` the only
  number primitive (today's `Rational`), `Series` the series protocol (today's
  `ConvergentSeries`), `Summation { k in … }` the series DSL.
- **Functions are not atoms.** `sqrt`, reciprocals and roots are `Power` with
  a `Value` exponent; trig and hyperbolic functions reduce to `exp`; every
  function evaluates through the `exp`/`log` series. Principal branch always.
- **Defer whenever there's doubt.** Construction only tidies (like terms,
  `i·i`, squarefree roots, same-base exponents, identities). Powers, products
  of sums and anything that could overflow `Int` stay symbolic until `==`,
  hashing, formatting or conversion needs them.
- **Construction never fails.** Undefined results are named
  `.undefined(reason)` values; `isDefined` and `try validated()` check them.
- **The target type decides precision.** No public tolerance. Conversions are
  `try T(approximating:rounding:)` and `try T(exactly:)`, always throwing,
  with no unlabeled init; integers must name a rounding rule.
- **Series:** only `term(_:) -> Expression` is required. Tail (a `TailBound`
  protocol), identity (a type, never a string), divergence and known values
  are optional with defaults, and set through modifiers (`.tail(.alternating)`,
  `.computing(Pi.self)`, `.divergent()`, `.value(_:for:)`).
- **Why not simplify everything:** Richardson's theorem makes zero-testing
  undecidable once `sin`, `exp` and `abs` are allowed. Exactness inside the
  normal form, honest bounds outside it; don't chase a full CAS.
- **`Rational` today:** backed by `Int`, lowest terms, positive denominator,
  overflow-checked. Edge cases to keep tested: comparing large fractions
  without overflowing cross-products, and `Int.min` boundary pairs.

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

The `Summation { k in … }` series DSL is in v1; see the design doc for its
modifiers.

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
