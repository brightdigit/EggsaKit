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

/// An exact fraction, always stored in lowest terms with a positive denominator.
///
/// `Rational(2, 4)` and `Rational(1, 2)` are the same value, so `==` and hashing
/// are plain field comparisons. This is the canonical-form idea the rest of
/// EggsaKit builds on.
///
/// Backed by `Int`. Every operation is overflow-checked and traps with a clear
/// message instead of wrapping; a `BigInt`-backed version comes later.
public struct Rational: Hashable, Sendable {
  /// `0/1`.
  public static let zero = Rational(0)
  /// `1/1`.
  public static let one = Rational(1)

  /// The numerator, carrying the sign.
  public let numerator: Int
  /// Always greater than zero.
  public let denominator: Int

  /// Whether the value is `0`.
  public var isZero: Bool { numerator == 0 }
  /// Whether the denominator is `1`.
  public var isInteger: Bool { denominator == 1 }

  /// `1 / self`.
  ///
  /// - Precondition: `self` is not zero.
  public var reciprocal: Rational {
    precondition(!isZero, "Rational: reciprocal of zero")
    return Rational(denominator, numerator)
  }

  /// Creates `numerator / denominator`, reduced to lowest terms.
  ///
  /// - Precondition: `denominator != 0`.
  public init(_ numerator: Int, _ denominator: Int = 1) {
    precondition(denominator != 0, "Rational: denominator is zero")
    let divisor = Self.gcd(numerator, denominator)
    var num = numerator / divisor
    var den = denominator / divisor
    if den < 0 {
      num = Self.checked(num.multipliedReportingOverflow(by: -1), "negation")
      den = Self.checked(den.multipliedReportingOverflow(by: -1), "negation")
    }
    self.numerator = num
    self.denominator = den
  }
}

// MARK: - Arithmetic

extension Rational {
  /// The negation of `value`.
  public static prefix func - (value: Rational) -> Rational {
    Rational(
      checked(value.numerator.multipliedReportingOverflow(by: -1), "negation"),
      value.denominator
    )
  }

  /// The sum, reduced to lowest terms.
  public static func + (lhs: Rational, rhs: Rational) -> Rational {
    // Use the lcm of the denominators to keep intermediates small.
    let divisor = gcd(lhs.denominator, rhs.denominator)
    let lhsScale = rhs.denominator / divisor
    let rhsScale = lhs.denominator / divisor
    let left = checked(lhs.numerator.multipliedReportingOverflow(by: lhsScale), "+")
    let right = checked(rhs.numerator.multipliedReportingOverflow(by: rhsScale), "+")
    return Rational(
      checked(left.addingReportingOverflow(right), "+"),
      checked(lhs.denominator.multipliedReportingOverflow(by: lhsScale), "+")
    )
  }

  /// The difference, reduced to lowest terms.
  public static func - (lhs: Rational, rhs: Rational) -> Rational {
    lhs + -rhs
  }

  /// The product, reduced to lowest terms.
  public static func * (lhs: Rational, rhs: Rational) -> Rational {
    // Cross-reduce first so (a/b)·(b/a) never overflows on the way to 1.
    let first = gcd(lhs.numerator, rhs.denominator)
    let second = gcd(rhs.numerator, lhs.denominator)
    let numerator = (lhs.numerator / first)
      .multipliedReportingOverflow(by: rhs.numerator / second)
    let denominator = (lhs.denominator / second)
      .multipliedReportingOverflow(by: rhs.denominator / first)
    return Rational(checked(numerator, "*"), checked(denominator, "*"))
  }

  /// The quotient, reduced to lowest terms.
  ///
  /// - Precondition: `rhs` is not zero.
  public static func / (lhs: Rational, rhs: Rational) -> Rational {
    precondition(!rhs.isZero, "Rational: division by zero")
    return lhs * rhs.reciprocal
  }

  /// Adds `rhs` to `lhs` in place.
  public static func += (lhs: inout Rational, rhs: Rational) { lhs = lhs + rhs }
  /// Subtracts `rhs` from `lhs` in place.
  public static func -= (lhs: inout Rational, rhs: Rational) { lhs = lhs - rhs }
  /// Multiplies `lhs` by `rhs` in place.
  public static func *= (lhs: inout Rational, rhs: Rational) { lhs = lhs * rhs }
  /// Divides `lhs` by `rhs` in place.
  ///
  /// - Precondition: `rhs` is not zero.
  public static func /= (lhs: inout Rational, rhs: Rational) { lhs = lhs / rhs }
}

// MARK: - Conformances

extension Rational: Comparable {
  /// Whether `lhs` is less than `rhs`.
  public static func < (lhs: Rational, rhs: Rational) -> Bool {
    // Denominators are positive, so cross-multiplying keeps the order.
    let left = checked(lhs.numerator.multipliedReportingOverflow(by: rhs.denominator), "<")
    let right = checked(rhs.numerator.multipliedReportingOverflow(by: lhs.denominator), "<")
    return left < right
  }
}

extension Rational: ExpressibleByIntegerLiteral {
  /// Creates the integer `value`, so `let three: Rational = 3` works.
  public init(integerLiteral value: Int) {
    self.init(value)
  }
}

extension Rational: CustomStringConvertible {
  /// `"3"` for integers, `"-1/2"` otherwise.
  public var description: String {
    isInteger ? "\(numerator)" : "\(numerator)/\(denominator)"
  }
}

// MARK: - Helpers

extension Rational {
  /// Greatest common divisor, always positive, with `gcd(0, 0) == 1` so it is
  /// always safe to divide by.
  internal static func gcd(_ lhs: Int, _ rhs: Int) -> Int {
    var larger = lhs.magnitude
    var smaller = rhs.magnitude
    while smaller != 0 {
      (larger, smaller) = (smaller, larger % smaller)
    }
    guard larger != 0 else {
      return 1
    }
    precondition(larger <= UInt(Int.max), "Rational: gcd overflow")
    return Int(larger)
  }

  /// The value of an overflow-reporting operation, trapping on overflow.
  internal static func checked(
    _ result: (partialValue: Int, overflow: Bool),
    _ operation: String
  ) -> Int {
    precondition(
      !result.overflow,
      "Rational: Int overflow in \(operation); BigInt support comes later"
    )
    return result.partialValue
  }
}
