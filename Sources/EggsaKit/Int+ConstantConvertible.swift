//
//  Int+ConstantConvertible.swift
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

extension Int: ConstantConvertible {
  /// The constant as an integer, if it reduces to one.
  internal init(exactly constant: some Constant) throws(ConversionError) {
    let value = constant.value
    guard value.imaginary == 0 else {
      throw .notReal
    }
    guard let rational = value.rational?.reduced else {
      throw .irrational
    }
    guard rational.denominator == 1 else {
      throw .notRepresentable
    }
    self = rational.numerator
  }

  /// Exact fractions round exactly; anything else rounds its approximation.
  internal init(_ constant: some Constant, rounding rule: FloatingPointRoundingRule)
    throws(ConversionError)
  {
    let value = constant.value
    guard value.imaginary == 0 else {
      throw .notReal
    }
    if let rational = value.rational {
      self = rational.rounded(rule)
      return
    }
    guard let rounded = Int(exactly: value.real.rounded(rule)) else {
      throw .outOfRange
    }
    self = rounded
  }
}
