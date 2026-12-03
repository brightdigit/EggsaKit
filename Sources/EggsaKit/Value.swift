//
//  Value.swift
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

/// A constant in normal form: a sum of terms, each with a nonzero rational
/// coefficient. `3π + 2√2` is `[π: 3, √2: 2]`.
///
/// Every value has exactly one representation, the way `Rational(2, 4)` is
/// `1/2`, so `==` and hashing compare the terms directly.
internal struct Value: Constant, Hashable, Sendable, ExpressibleByIntegerLiteral {
  // swiftlint:disable:next identifier_name
  internal static var pi: Value { Pi().value }
  // swiftlint:disable:next identifier_name
  internal static var i: Value { ImaginaryUnit().value }
  // swiftlint:disable:next identifier_name
  internal static var e: Value { Euler().value }

  /// Never holds a zero coefficient; an empty dictionary is 0.
  internal let terms: [Term: Rational]

  internal var value: Value { self }

  /// The exact fraction, when no atoms are left.
  internal var rational: Rational? {
    if terms.isEmpty {
      return Rational(0)
    }
    guard terms.count == 1 else {
      return nil
    }
    return terms[.one]
  }

  internal init(terms: [Term: Rational]) {
    self.terms = terms.filter { $0.value != Rational(0) }
  }

  internal init(integerLiteral value: Int) { self.init(Rational(value)) }
  internal init(_ value: Int) { self.init(Rational(value)) }
  internal init(_ value: Rational) { self.init(terms: [.one: value]) }

  /// The atom on its own. A `SquareRoot` must already be squarefree; build
  /// roots with `Value.sqrt(_:)`.
  internal init(atom: AnyAtom) { self.init(terms: [Term(atom): Rational(1)]) }
}
