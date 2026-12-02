//
//  Value+Bounds.swift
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

extension Value {
  /// The atom widths a conversion tries, from cheap to the 62-bit limit.
  internal static let boundsPrecisions = [8, 16, 24, 32, 40, 48, 56, 60]

  /// No imaginary part. Real atoms give an exactly-zero imaginary interval,
  /// and the normal form has already cancelled any `i` terms that sum to 0.
  internal var isReal: Bool { bounds(bits: 1).imaginary.isZero }

  /// A box containing the value, built from each atom's bounds at `bits`.
  internal func bounds(bits: Int) -> ComplexBox {
    terms.reduce(ComplexBox.zero) { sum, entry in
      let (term, coefficient) = entry
      let product = term.atoms.reduce(ComplexBox(real: Interval(coefficient))) { partial, factor in
        let atom = factor.key.base.bounds(bits: bits)
        return (0..<factor.value).reduce(partial) { running, _ in running * atom }
      }
      return sum + product
    }
  }
}
