//
//  Interval+Arithmetic.swift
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

extension Interval {
  internal static prefix func - (operand: Interval) -> Interval {
    Interval(lower: -operand.upper, upper: -operand.lower)
  }

  internal static func + (lhs: Interval, rhs: Interval) -> Interval {
    Interval(
      lower: Dyadic.adding(lhs.lower, rhs.lower, roundingUp: false),
      upper: Dyadic.adding(lhs.upper, rhs.upper, roundingUp: true)
    )
  }

  internal static func - (lhs: Interval, rhs: Interval) -> Interval { lhs + -rhs }

  internal static func += (lhs: inout Interval, rhs: Interval) { lhs = lhs + rhs }

  /// The smallest and largest of the four corner products, rounded outward.
  internal static func * (lhs: Interval, rhs: Interval) -> Interval {
    let corners = [
      (lhs.lower, rhs.lower), (lhs.lower, rhs.upper), (lhs.upper, rhs.lower),
      (lhs.upper, rhs.upper),
    ]
    let lows = corners.map { Dyadic.multiplying($0, $1, roundingUp: false) }
    let highs = corners.map { Dyadic.multiplying($0, $1, roundingUp: true) }
    return Interval(
      lower: lows.dropFirst().reduce(lows[0], min),
      upper: highs.dropFirst().reduce(highs[0], max)
    )
  }
}
