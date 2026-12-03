//
//  Rational.swift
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

/// A fraction, always in lowest terms with a positive denominator, so
/// `Rational(2, 4) == Rational(1, 2)` is a plain field comparison.
///
/// Backed by `Int` until BigInt lands. Arithmetic traps on overflow rather
/// than wrapping.
internal struct Rational: Constant, Hashable, Sendable {
  internal let numerator: Int
  internal let denominator: Int

  internal var value: Value { Value(self) }

  /// The nearest `Double`, for stand-in arithmetic only.
  internal var approximation: Double { Double(numerator) / Double(denominator) }

  /// `numerator / denominator` in lowest terms. Traps when `denominator` is
  /// zero, or when the reduced fraction doesn't fit in `Int` (`1 / Int.min`).
  internal init(_ numerator: Int, _ denominator: Int = 1) {
    precondition(denominator != 0, "Rational with a zero denominator")
    guard numerator != 0 else {
      self.numerator = 0
      self.denominator = 1
      return
    }
    // Work on magnitudes so Int.min's 2^63 doesn't overflow.
    let divisor = Self.gcd(numerator.magnitude, denominator.magnitude)
    let top = numerator.magnitude / divisor
    let bottom = denominator.magnitude / divisor
    let isNegative = (numerator < 0) != (denominator < 0)
    if isNegative {
      precondition(top <= Int.min.magnitude, "Rational numerator overflows Int")
      self.numerator = top == Int.min.magnitude ? Int.min : -Int(top)
    } else {
      self.numerator = Int(top)
    }
    self.denominator = Int(bottom)
  }

  internal static func gcd(_ lhs: UInt, _ rhs: UInt) -> UInt {
    var (larger, smaller) = (lhs, rhs)
    while smaller != 0 {
      (larger, smaller) = (smaller, larger % smaller)
    }
    return larger
  }

  /// The gcd of two integers, at least one of them a denominator, so the
  /// result fits in `Int`.
  internal static func gcd(_ lhs: Int, _ rhs: Int) -> Int {
    Int(gcd(lhs.magnitude, rhs.magnitude))
  }
}
