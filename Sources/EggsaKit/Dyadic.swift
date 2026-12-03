//
//  Dyadic.swift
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

/// A binary fraction m·2ᵉ with a 62-bit mantissa: the endpoint type of an
/// `Interval`.
///
/// Every operation takes a direction and rounds that way, so an interval built
/// from them always contains the true value. Normalized: `mantissa` is 0 with
/// `exponent` 0, or its magnitude is in [2⁶¹, 2⁶²), so each value has one
/// representation and `==` is a field comparison.
internal struct Dyadic: Hashable, Sendable {
  internal static let zero = Dyadic(normalizedMantissa: 0, exponent: 0)

  internal let mantissa: Int
  internal let exponent: Int

  /// The caller guarantees the pair is already normalized.
  internal init(normalizedMantissa mantissa: Int, exponent: Int) {
    self.mantissa = mantissa
    self.exponent = exponent
  }

  /// ±(high·2⁶⁴ + low)·2^exponent, rounded to 62 bits toward +∞ when
  /// `roundingUp` and toward −∞ otherwise. `inexact` means the true magnitude
  /// is a little more than given, by less than one unit of `low`.
  internal init(
    isNegative: Bool,
    high: UInt,
    low: UInt,
    exponent: Int,
    inexact: Bool = false,
    roundingUp: Bool
  ) {
    guard high != 0 || low != 0 else {
      self.init(normalizedMantissa: 0, exponent: 0)
      return
    }
    let awayFromZero = roundingUp != isNegative
    let length = high != 0 ? 128 - high.leadingZeroBitCount : 64 - low.leadingZeroBitCount
    var magnitude: UInt
    var exponent = exponent
    if length > 62 {
      let shift = length - 62
      let (shifted, lost) = Self.shiftRight(high: high, low: low, by: shift)
      magnitude = shifted
      exponent += shift
      if (lost || inexact) && awayFromZero {
        magnitude += 1
      }
    } else {
      magnitude = low
      if inexact && awayFromZero {
        magnitude += 1
      }
      let shift = 62 - (64 - magnitude.leadingZeroBitCount)
      magnitude = shift >= 0 ? magnitude << shift : magnitude >> -shift
      exponent -= shift
    }
    if magnitude == 1 << 62 {
      magnitude >>= 1
      exponent += 1
    }
    self.init(
      normalizedMantissa: isNegative ? -Int(magnitude) : Int(magnitude),
      exponent: exponent
    )
  }

  /// A signed 128-bit value (two's complement) times 2^exponent, rounded.
  internal init(signedHigh: Int, low: UInt, exponent: Int, roundingUp: Bool) {
    guard signedHigh < 0 else {
      self.init(
        isNegative: false,
        high: UInt(bitPattern: signedHigh),
        low: low,
        exponent: exponent,
        roundingUp: roundingUp
      )
      return
    }
    let negatedLow = ~low &+ 1
    let negatedHigh = ~UInt(bitPattern: signedHigh) &+ (negatedLow == 0 ? 1 : 0)
    self.init(
      isNegative: true,
      high: negatedHigh,
      low: negatedLow,
      exponent: exponent,
      roundingUp: roundingUp
    )
  }

  /// `value`·2^exponent, exactly.
  internal init(_ value: Int, exponent: Int = 0) {
    self.init(
      isNegative: value < 0,
      high: 0,
      low: value.magnitude,
      exponent: exponent,
      roundingUp: false
    )
  }

  private static func shiftRight(high: UInt, low: UInt, by shift: Int) -> (
    value: UInt, lost: Bool
  ) {
    if shift < 64 {
      let lost = low & ((1 << shift) - 1) != 0
      return ((low >> shift) | (high << (64 - shift)), lost)
    }
    let highShift = shift - 64
    let lost = low != 0 || high & ((1 << highShift) - 1) != 0
    return (high >> highShift, lost)
  }
}
