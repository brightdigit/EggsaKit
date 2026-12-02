//
//  Interval.swift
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

/// A real number known to lie in `lower...upper`.
internal struct Interval: Hashable, Sendable {
  internal static let zero = Interval(exactly: .zero)

  internal let lower: Dyadic
  internal let upper: Dyadic

  /// Exactly zero, not merely containing it.
  internal var isZero: Bool { lower == .zero && upper == .zero }

  /// Some point inside, for a first guess.
  internal var midpoint: Dyadic { Dyadic.adding(lower, upper, roundingUp: false).halved }

  internal init(lower: Dyadic, upper: Dyadic) {
    precondition(lower <= upper, "Interval bounds out of order")
    self.lower = lower
    self.upper = upper
  }

  internal init(exactly value: Dyadic) { self.init(lower: value, upper: value) }

  internal init(_ value: Rational) {
    self.init(
      lower: Dyadic(value, roundingUp: false),
      upper: Dyadic(value, roundingUp: true)
    )
  }
}
