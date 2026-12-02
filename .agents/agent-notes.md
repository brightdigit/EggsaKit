# Agent notes: corrections and standing directives

Read this file at the start of every session, before doing any work.

- Append one line per directive, proactively and without being asked,
  whenever the maintainer corrects you or gives an always/never instruction.
- One line per entry, newest at the bottom, each prefixed with its date.
- When a directive supersedes an earlier one, update or remove the stale line
  rather than leaving both.

---

- 2026-12-02: Model constants and atoms as protocols (`Constant`, `Atom`, like SwiftUI's `View`), not enum cases; the normal form keys on type-erased `AnyAtom`.
- 2026-12-02: Always put each type and each extension in its own file.
- 2026-12-02: Agent files live in `.agents/`; `.claude` is only a symlink to it. Write to `.agents/` paths.
- 2026-12-02: Exactness is the product; conversion to `Double`/`Float`/`Int` is a final rounding step. Don't let numeric accuracy (ulps, digits, BigInt) drive design decisions unless the maintainer makes it a goal.
