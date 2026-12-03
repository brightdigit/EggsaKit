//
//  Rational+Rounding.swift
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
  /// The nearest integer under `rule`, computed exactly.
  internal func rounded(_ rule: FloatingPointRoundingRule) -> Int {
    let fraction = reduced
    let quotient = fraction.numerator / fraction.denominator  // truncates toward zero
    let remainder = fraction.numerator % fraction.denominator  // same sign as numerator
    guard remainder != 0 else {
      return quotient
    }
    let away = quotient + (remainder > 0 ? 1 : -1)
    let twiceRemainder = 2 * abs(remainder)
    switch rule {
    case .towardZero:
      return quotient
    case .awayFromZero:
      return away
    case .down:
      return remainder < 0 ? away : quotient
    case .up:
      return remainder > 0 ? away : quotient
    case .toNearestOrAwayFromZero:
      return twiceRemainder >= fraction.denominator ? away : quotient
    case .toNearestOrEven:
      if twiceRemainder == fraction.denominator {
        return quotient.isMultiple(of: 2) ? quotient : away
      }
      return twiceRemainder > fraction.denominator ? away : quotient
    @unknown default:
      return twiceRemainder >= fraction.denominator ? away : quotient
    }
  }
}
