# Playgrounds module needs a guard

`import Playgrounds` and `#Playground { }` only resolve in Xcode. With the
open-source Swift 6.4 toolchain, `swift build` fails with "unable to resolve
module dependency: 'Playgrounds'", which would also break CI on Linux,
Windows, Android and Wasm.

**How to apply:** wrap both the import and every `#Playground` block (plus
any helper types only the playground uses) in `#if canImport(Playgrounds)`.
`swift build` then skips the block, so check playground code separately (for
example, by compiling a copy with the macro swapped for a plain function).
