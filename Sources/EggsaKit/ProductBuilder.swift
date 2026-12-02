//
//  ProductBuilder.swift
//  EggsaKit
//
//  Created by Leo Dion.
//  Copyright © 2026 BrightDigit.
//
//  Permission is hereby granted, free of charge, to any person
//  obtaining a copy of this software and associated documentation
//  files (the “Software”), to deal in the Software without
//  restriction, including without limitation the rights to use,
//  copy, modify, merge, publish, distribute, sublicense, and/or
//  sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following
//  conditions:
//
//  The above copyright notice and this permission notice shall be
//  included in all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND,
//  EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
//  OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
//  NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
//  HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
//  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
//  OTHER DEALINGS IN THE SOFTWARE.
//

/// Folds each line of a `Product { }` into a running product.
@resultBuilder
internal enum ProductBuilder {
  // Lift every kind of line into the working type. Anything that conforms to
  // `Constant` (Pi(), Rational, your own types) takes the same path.
  internal static func buildExpression(_ value: Int) -> Value { Value(value) }
  internal static func buildExpression(_ constant: some Constant) -> Value { constant.value }
  // Must stay: without it, `Value.value` (which inherits a builder from
  // `Constant`) would call `buildExpression(some Constant)` on itself forever.
  internal static func buildExpression(_ value: Value) -> Value { value }

  // Fold line by line, so the value reduces as it's built.
  internal static func buildPartialBlock(first: Value) -> Value { first }
  internal static func buildPartialBlock(accumulated: Value, next: Value) -> Value {
    accumulated * next
  }

  // An empty block or a skipped `if` contributes the identity: 1 for a product.
  // Identity and operator are the only differences from `SumBuilder`: the
  // seam for a later generic `ValueBuilder<Op>`.
  internal static func buildBlock() -> Value { 1 }
  internal static func buildOptional(_ value: Value?) -> Value { value ?? 1 }

  internal static func buildEither(first value: Value) -> Value { value }
  internal static func buildEither(second value: Value) -> Value { value }

  // Each `for` iteration is already folded; combine the iterations the same way.
  internal static func buildArray(_ values: [Value]) -> Value {
    values.reduce(nil) { partial, next in partial.map { $0 * next } ?? next } ?? 1
  }

  internal static func buildFinalResult(_ value: Value) -> Value { value }
}
