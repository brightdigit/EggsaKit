//
//  ConstantConvertible+BinaryFloatingPoint.swift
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

extension ConstantConvertible where Self: BinaryFloatingPoint {
  /// Exact when the value is a fraction whose reduced denominator is a power
  /// of two and whose numerator fits the significand.
  internal init(exactly constant: some Constant) throws(ConversionError) {
    let value = constant.value
    guard value.isReal else {
      throw .notReal
    }
    guard let rational = value.rational else {
      throw .irrational
    }
    guard rational.denominator & (rational.denominator - 1) == 0,
      let numerator = Self(exactly: rational.numerator),
      let denominator = Self(exactly: rational.denominator)
    else {
      throw .notRepresentable
    }
    self = numerator / denominator
  }

  /// The constant rounded with `rule`, proven: narrows the value's bounds
  /// until they fit in one `Self`'s rounding cell. One implementation for
  /// `Double`, `Float` and any other binary float.
  internal init(_ constant: some Constant, rounding rule: FloatingPointRoundingRule)
    throws(ConversionError)
  {
    let value = constant.value
    guard value.isReal else {
      throw .notReal
    }
    for bits in Value.boundsPrecisions {
      let bounds = value.bounds(bits: bits).real
      let guess = bounds.midpoint.approximation(as: Self.self)
      guard guess.isFinite, guess.nextUp.isFinite, guess.nextDown.isFinite else {
        throw .outOfRange
      }
      if let result = RoundingCell.resolve(
        bounds,
        rule: rule,
        near: guess,
        previous: \.nextDown,
        next: \.nextUp,
        exactly: { Dyadic(exactly: $0) },
        isEven: { $0.significandBitPattern.isMultiple(of: 2) }
      ) {
        self = result
        return
      }
    }
    throw .precisionLimitReached
  }
}
