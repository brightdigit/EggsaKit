//
//  BBPComponent.swift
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

/// Σ 1/(16ᵏ·(8k + offset)): one of the four sums in the BBP formula for π.
///
/// Every term after n is at most 1/(16ⁿ⁺¹·8(n+1)), and those form a
/// geometric series, so the tail is at most 1/(8(n+1)·16ⁿ).
internal struct BBPComponent: ConvergentSeries {
  internal let offset: Int

  internal var description: String { "Σ 1/(16ᵏ(8k+\(offset)))" }

  internal init(_ offset: Int) { self.offset = offset }

  private static func power(_ exponent: Int) -> Int {
    (0..<exponent).reduce(1) { product, _ in product * 16 }
  }

  internal func term(_ index: Int) -> Rational {
    Rational(1, Self.power(index) * (8 * index + offset))
  }

  internal func tail(after index: Int) -> Rational {
    Rational(1, 8 * (index + 1) * Self.power(index))
  }
}
