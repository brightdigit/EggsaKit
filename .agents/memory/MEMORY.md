# Project memory

This directory is the project's memory store, versioned in git. It replaces
any agent's native or global memory for this project: never save
project-scoped memories anywhere else.

## Convention

- One markdown file per fact worth remembering: decisions, constraints,
  gotchas, and context that the code and git history don't show.
- Each file gets a one-line entry in the index below:
  `- [Title](file.md): one-line hook`.
- Update or delete a memory file that turns out to be wrong; don't leave
  stale ones beside new ones.
- Corrections and always/never directives go in `../agent-notes.md`, not here.

## Index

- [Playgrounds module needs a guard](playgrounds-module-guard.md): `swift build` can't see `Playgrounds`; wrap it in `#if canImport`.
- [Series choice is computation-only](series-choice-is-computation-only.md): `Pi(.bbp) == Pi()`; the enum only picks how to approximate.
- [Int-backed Rational overflow](int-backed-rational-overflow.md): exact series terms overflow `Int`; the fix is evaluating terms as bounds, not BigInt.
- [Do we need BigInt? (resolved: no)](bigint-decision.md): no BigInt in v1; bounds for evaluation, deferral for exact overflow.
- [Lint debt from the stream sketch](stream-lint-debt.md): `make lint` already fails on stream code and rewraps the playground; revert untouched files.
- [Objectives and design decisions](../Objectives%20and%20Design%20Decisions.md): the agreed v1 design (Dec 3, 2026). Read before changing any public API.
