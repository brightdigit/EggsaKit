//
//  RoundingCell.swift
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

/// Every real number that rounds to one candidate under a rounding rule.
///
/// For `.down` the cell of x is [x, x.next); for `.toNearestOrEven` it runs
/// from the midpoint below x to the midpoint above, closed only when x is
/// even. If a value's bounds fit inside one cell, the rounded result is
/// proven.
internal struct RoundingCell {
  internal let lower: Dyadic
  internal let includesLower: Bool
  internal let upper: Dyadic
  internal let includesUpper: Bool

  /// The cell of `candidate`, given its neighbours in the target type.
  internal init(
    previous: Dyadic,
    candidate: Dyadic,
    next: Dyadic,
    isEven: Bool,
    rule: FloatingPointRoundingRule
  ) {
    // Neighbours in Double, Float or Int differ by a few bits: the sum is exact.
    let below = Dyadic.adding(previous, candidate, roundingUp: false).halved
    let above = Dyadic.adding(candidate, next, roundingUp: false).halved
    let sign = candidate.mantissa.signum()
    switch rule {
    case .toNearestOrEven:
      (lower, includesLower, upper, includesUpper) = (below, isEven, above, isEven)
    case .down:
      (lower, includesLower, upper, includesUpper) = (candidate, true, next, false)
    case .up:
      (lower, includesLower, upper, includesUpper) = (previous, false, candidate, true)
    case .towardZero:
      (lower, includesLower, upper, includesUpper) =
        sign > 0
        ? (candidate, true, next, false)
        : sign < 0 ? (previous, false, candidate, true) : (previous, false, next, false)
    case .awayFromZero:
      (lower, includesLower, upper, includesUpper) =
        sign > 0
        ? (previous, false, candidate, true)
        : sign < 0 ? (candidate, true, next, false) : (candidate, true, candidate, true)
    case .toNearestOrAwayFromZero:
      (lower, includesLower, upper, includesUpper) = (below, sign > 0, above, sign < 0)
    @unknown default:
      (lower, includesLower, upper, includesUpper) = (below, sign > 0, above, sign < 0)
    }
  }

  internal func contains(_ interval: Interval) -> Bool {
    let lowerFits = includesLower ? lower <= interval.lower : lower < interval.lower
    let upperFits = includesUpper ? interval.upper <= upper : interval.upper < upper
    return lowerFits && upperFits
  }
}
