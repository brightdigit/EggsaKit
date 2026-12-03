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
    guard value.imaginary == 0 else {
      throw .notReal
    }
    guard let rational = value.rational?.reduced else {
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

  /// Stand-in: `rule` only applies to exact fractions so far. An irrational
  /// value rounds to nearest via `Double` (so `Float` double-rounds); the
  /// real version narrows an interval until the rule picks one neighbour.
  internal init(_ constant: some Constant, rounding rule: FloatingPointRoundingRule)
    throws(ConversionError)
  {
    let value = constant.value
    guard value.imaginary == 0 else {
      throw .notReal
    }
    if let exact = try? Self(exactly: constant) {
      self = exact
      return
    }
    let rounded = Self(value.real)
    guard rounded.isFinite else {
      throw .outOfRange
    }
    self = rounded
  }
}
