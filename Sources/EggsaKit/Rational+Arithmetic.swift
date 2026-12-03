//
//  Rational+Arithmetic.swift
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

extension Rational {
  internal static prefix func - (operand: Rational) -> Rational {
    Rational(-operand.numerator, operand.denominator)
  }

  /// Divides by the gcd of the denominators first, to keep products small.
  internal static func + (lhs: Rational, rhs: Rational) -> Rational {
    let divisor = gcd(lhs.denominator, rhs.denominator)
    let left = lhs.numerator * (rhs.denominator / divisor)
    let right = rhs.numerator * (lhs.denominator / divisor)
    return Rational(left + right, lhs.denominator / divisor * rhs.denominator)
  }

  internal static func - (lhs: Rational, rhs: Rational) -> Rational {
    lhs + -rhs
  }

  /// Cancels across the two fractions first, to keep products small.
  internal static func * (lhs: Rational, rhs: Rational) -> Rational {
    let leftCross = gcd(lhs.numerator, rhs.denominator)
    let rightCross = gcd(rhs.numerator, lhs.denominator)
    return Rational(
      (lhs.numerator / leftCross) * (rhs.numerator / rightCross),
      (lhs.denominator / rightCross) * (rhs.denominator / leftCross)
    )
  }

  /// Traps when `rhs` is zero; `FormulaError.divisionByZero` comes later.
  internal static func / (lhs: Rational, rhs: Rational) -> Rational {
    precondition(rhs.numerator != 0, "Division by zero")
    return lhs * Rational(rhs.denominator, rhs.numerator)
  }

  internal static func += (lhs: inout Rational, rhs: Rational) { lhs = lhs + rhs }

  internal static func *= (lhs: inout Rational, rhs: Rational) { lhs = lhs * rhs }
}
