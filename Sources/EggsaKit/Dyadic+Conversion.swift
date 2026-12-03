//
//  Dyadic+Conversion.swift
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
  /// `value`, rounded up or down to 62 bits.
  internal init(_ value: Rational, roundingUp: Bool) {
    guard value.numerator != 0 else {
      self.init(normalizedMantissa: 0, exponent: 0)
      return
    }
    let numerator = value.numerator.magnitude
    let denominator = UInt(value.denominator)
    // Scale so numerator·2^shift / denominator lands in [2⁶², 2⁶⁴).
    let shift = 63 - (64 - numerator.leadingZeroBitCount) + (64 - denominator.leadingZeroBitCount)
    let high: UInt
    let low: UInt
    if shift < 64 {
      (high, low) = (numerator >> (64 - shift), numerator << shift)
    } else {
      (high, low) = (numerator << (shift - 64), 0)
    }
    let (quotient, remainder) = denominator.dividingFullWidth((high, low))
    self.init(
      isNegative: value.numerator < 0,
      high: 0,
      low: quotient,
      exponent: -shift,
      inexact: remainder != 0,
      roundingUp: roundingUp
    )
  }

  /// A finite float, exactly. Its significand must fit in 62 bits, which
  /// covers `Double`, `Float` and `Float16` but not `Float80`.
  internal init<Number: BinaryFloatingPoint>(exactly value: Number) {
    precondition(value.isFinite, "Dyadic can't hold \(value)")
    precondition(Number.significandBitCount <= 61, "\(Number.self) has too many significand bits")
    guard value != 0 else {
      self.init(normalizedMantissa: 0, exponent: 0)
      return
    }
    let scale = Number(
      sign: .plus,
      exponent: Number.Exponent(Number.significandBitCount),
      significand: 1
    )
    self.init(
      isNegative: value < 0,
      high: 0,
      low: UInt(value.magnitude.significand * scale),
      exponent: Int(value.exponent) - Number.significandBitCount,
      roundingUp: false
    )
  }

  /// The nearest `Number`, give or take: a starting guess, not a result.
  internal func approximation<Number: BinaryFloatingPoint>(as _: Number.Type) -> Number {
    guard mantissa != 0 else {
      return 0
    }
    return Number(
      sign: mantissa < 0 ? .minus : .plus,
      exponent: Number.Exponent(exponent),
      significand: Number(mantissa.magnitude)
    )
  }
}
