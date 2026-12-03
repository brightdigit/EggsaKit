# Agent notes: corrections and standing directives

Read this file at the start of every session, before doing any work.

- Append one line per directive, proactively and without being asked,
  whenever the maintainer corrects you or gives an always/never instruction.
- One line per entry, newest at the bottom, each prefixed with its date.
- When a directive supersedes an earlier one, update or remove the stale line
  rather than leaving both.

---

- 2026-12-03: Model constants and atoms as protocols, like SwiftUI's `View`: `Value` is the protocol (was `Constant`), `Expression` the concrete normal form, keyed on type-erased atoms.
- 2026-12-02: Always put each type and each extension in its own file.
- 2026-12-02: Agent files live in `.agents/`; `.claude` is only a symlink to it. Write to `.agents/` paths.
- 2026-12-02: Exactness is the product; conversion to `Double`/`Float`/`Int` is a final rounding step. Don't let numeric accuracy (ulps, digits, BigInt) drive design decisions unless the maintainer makes it a goal.
- 2026-12-03: Defer whenever there's doubt: keep expressions as written and only tidy cheaply at construction; expand or compute only when `==`, hashing, formatting or conversion needs it.
- 2026-12-03: Functions (`sqrt`, `sin`, reciprocal) are functions, never atoms; `sqrt` and `1/x` are `Power` with a `Value` exponent.
- 2026-12-03: Series `term(_:)` and `tail` return `Expression`, never `Fraction`/`Rational`. Series identity is a type, never a string.
- 2026-12-03: No tolerance or digits parameter in the public API; the target number type decides precision.
- 2026-12-03: When grilling or interviewing the maintainer, ask one question at a time.
