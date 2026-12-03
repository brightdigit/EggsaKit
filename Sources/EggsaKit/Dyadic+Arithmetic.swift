//
//  Dyadic+Arithmetic.swift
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

extension Dyadic {
  /// Exact: halving only changes the exponent.
  internal var halved: Dyadic {
    mantissa == 0 ? self : Dyadic(normalizedMantissa: mantissa, exponent: exponent - 1)
  }

  internal static prefix func - (operand: Dyadic) -> Dyadic {
    Dyadic(normalizedMantissa: -operand.mantissa, exponent: operand.exponent)
  }

  /// `lhs + rhs`, rounded up or down.
  internal static func adding(_ lhs: Dyadic, _ rhs: Dyadic, roundingUp: Bool) -> Dyadic {
    if lhs.mantissa == 0 {
      return rhs
    }
    if rhs.mantissa == 0 {
      return lhs
    }
    let (big, small) = lhs.exponent >= rhs.exponent ? (lhs, rhs) : (rhs, lhs)
    let gap = big.exponent - small.exponent
    guard gap <= 64 else {
      return nudged(big, toward: small, roundingUp: roundingUp)
    }
    let (shiftedHigh, shiftedLow) = shifted(big.mantissa, by: gap)
    let (low, carry) = shiftedLow.addingReportingOverflow(UInt(bitPattern: small.mantissa))
    let high = shiftedHigh &+ (small.mantissa >> 63) &+ (carry ? 1 : 0)
    return Dyadic(signedHigh: high, low: low, exponent: small.exponent, roundingUp: roundingUp)
  }

  /// `big` adjusted for a `small` so far below it that it's under one unit of
  /// `big`'s last place (|small| < 2^(big.exponent − 3)): only the rounding
  /// direction can see it.
  private static func nudged(_ big: Dyadic, toward small: Dyadic, roundingUp: Bool) -> Dyadic {
    guard (small.mantissa > 0) == roundingUp else {
      return big
    }
    return Dyadic(big.mantissa + (roundingUp ? 1 : -1), exponent: big.exponent)
  }

  /// `mantissa · 2^gap` as a signed 128-bit (high, low) pair, for 0 ≤ gap ≤ 64.
  private static func shifted(_ mantissa: Int, by gap: Int) -> (high: Int, low: UInt) {
    switch gap {
    case 0:
      (mantissa >> 63, UInt(bitPattern: mantissa))
    case 64:
      (mantissa, 0)
    default:
      (mantissa >> (64 - gap), UInt(bitPattern: mantissa) << gap)
    }
  }

  /// `lhs · rhs`, rounded up or down.
  internal static func multiplying(_ lhs: Dyadic, _ rhs: Dyadic, roundingUp: Bool) -> Dyadic {
    guard lhs.mantissa != 0, rhs.mantissa != 0 else {
      return .zero
    }
    let product = lhs.mantissa.magnitude.multipliedFullWidth(by: rhs.mantissa.magnitude)
    return Dyadic(
      isNegative: (lhs.mantissa < 0) != (rhs.mantissa < 0),
      high: product.high,
      low: product.low,
      exponent: lhs.exponent + rhs.exponent,
      roundingUp: roundingUp
    )
  }
}
