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
    let quotient = numerator / denominator  // truncates toward zero
    let remainder = numerator % denominator  // same sign as numerator
    guard remainder != 0 else {
      return quotient
    }
    let away = quotient + (remainder > 0 ? 1 : -1)
    return roundsAway(rule, quotient: quotient, remainder: remainder) ? away : quotient
  }

  /// Whether `rule` moves a value with this nonzero `remainder` away from
  /// zero, past the truncated `quotient`.
  private func roundsAway(
    _ rule: FloatingPointRoundingRule,
    quotient: Int,
    remainder: Int
  ) -> Bool {
    switch rule {
    case .towardZero:
      return false
    case .awayFromZero:
      return true
    case .down:
      return remainder < 0
    case .up:
      return remainder > 0
    default:
      return roundsAwayToNearest(rule, quotient: quotient, remainder: remainder)
    }
  }

  /// The to-nearest rules: past the halfway point goes away from zero; a tie
  /// goes to the even neighbour for `.toNearestOrEven`, else away from zero.
  private func roundsAwayToNearest(
    _ rule: FloatingPointRoundingRule,
    quotient: Int,
    remainder: Int
  ) -> Bool {
    let twiceRemainder = 2 * abs(remainder)
    guard twiceRemainder == denominator else {
      return twiceRemainder > denominator
    }
    return rule == .toNearestOrEven ? !quotient.isMultiple(of: 2) : true
  }
}
