//
//  Arctan.swift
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

/// arctan(1/n) = Σ (−1)ᵏ / ((2k + 1)·n²ᵏ⁺¹), for n ≥ 2.
///
/// The series alternates with shrinking terms, so the tail is bounded by the
/// first term left out.
internal struct Arctan: ConvergentSeries {
  internal let reciprocal: Int

  internal var description: String { "arctan(1/\(reciprocal))" }

  internal init(_ reciprocal: Int) {
    precondition(reciprocal >= 2, "arctan(1/n) converges fast enough only for n ≥ 2")
    self.reciprocal = reciprocal
  }

  internal func term(_ index: Int) -> Rational {
    let exponent = 2 * index + 1
    let power = (0..<exponent).reduce(1) { product, _ in product * reciprocal }
    return Rational(index.isMultiple(of: 2) ? 1 : -1, exponent * power)
  }

  internal func tail(after index: Int) -> Rational {
    let next = term(index + 1)
    return Rational(abs(next.numerator), next.denominator)
  }
}
