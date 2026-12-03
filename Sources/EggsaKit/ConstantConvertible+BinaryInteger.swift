//
//  ConstantConvertible+BinaryInteger.swift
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

extension ConstantConvertible where Self: FixedWidthInteger {
  /// The constant as an integer, if it reduces to one.
  internal init(exactly constant: some Constant) throws(ConversionError) {
    let value = constant.value
    guard value.isReal else {
      throw .notReal
    }
    guard let rational = value.rational else {
      throw .irrational
    }
    guard rational.denominator == 1 else {
      throw .notRepresentable
    }
    guard let integer = Self(exactly: rational.numerator) else {
      throw .outOfRange
    }
    self = integer
  }

  /// Exact fractions round exactly. Anything else narrows its bounds until
  /// they fit in one integer's rounding cell, so `π + 9/10` rounds down to 4,
  /// not 3 + 0.
  internal init(_ constant: some Constant, rounding rule: FloatingPointRoundingRule)
    throws(ConversionError)
  {
    let value = constant.value
    guard value.isReal else {
      throw .notReal
    }
    if let rational = value.rational {
      guard let integer = Self(exactly: rational.rounded(rule)) else {
        throw .outOfRange
      }
      self = integer
      return
    }
    for bits in Value.boundsPrecisions {
      let bounds = value.bounds(bits: bits).real
      guard
        let guess = Self(exactly: bounds.midpoint.approximation(as: Double.self).rounded(rule)),
        guess > .min, guess < .max
      else {
        throw .outOfRange
      }
      if let result = RoundingCell.resolve(
        bounds,
        rule: rule,
        near: guess,
        previous: { $0 - 1 },
        next: { $0 + 1 },
        exactly: { Dyadic(Int($0)) },
        isEven: { $0.isMultiple(of: 2) }
      ) {
        self = result
        return
      }
    }
    throw .precisionLimitReached
  }
}
