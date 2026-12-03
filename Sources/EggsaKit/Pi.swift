//
//  Pi.swift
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

/// π.
///
/// Every `Pi` is the same value and the same atom, whichever series it was
/// made with: `Pi(.bbp) == Pi()`. The series only decides how π is computed.
internal struct Pi: ConvergentSeries {  // swiftlint:disable:this type_name
  internal let series: Series

  internal var description: String { "π" }

  internal init(_ series: Series = .machin) { self.series = series }

  internal static func == (_: Pi, _: Pi) -> Bool { true }

  /// Exact terms trap after a few k until `Rational` is BigInt-backed.
  internal func term(_ index: Int) -> Rational {
    switch series {
    case .machin:
      Rational(16) * Arctan(5).term(index) + Rational(-4) * Arctan(239).term(index)
    case .bbp:
      Rational(4) * BBPComponent(1).term(index)
        + Rational(-2) * BBPComponent(4).term(index)
        + Rational(-1) * BBPComponent(5).term(index)
        + Rational(-1) * BBPComponent(6).term(index)
    }
  }

  internal func tail(after index: Int) -> Rational {
    switch series {
    case .machin:
      Rational(16) * Arctan(5).tail(after: index) + Rational(4) * Arctan(239).tail(after: index)
    case .bbp:
      Rational(4) * BBPComponent(1).tail(after: index)
        + Rational(2) * BBPComponent(4).tail(after: index)
        + BBPComponent(5).tail(after: index)
        + BBPComponent(6).tail(after: index)
    }
  }

  internal func hash(into _: inout Hasher) {}

  /// Sums each part separately, splitting the error budget, so every part
  /// stays inside `Int`. Drop this once `Rational` is BigInt-backed and the
  /// default term-by-term sum works.
  internal func approximate(within tolerance: Double) -> (real: Double, imaginary: Double) {
    switch series {
    case .machin:  // 16·ε₁ + 4·ε₂ ≤ ε
      let fifth = Arctan(5).approximate(within: tolerance / 32).real
      let twoThirtyNinth = Arctan(239).approximate(within: tolerance / 8).real
      return (16 * fifth - 4 * twoThirtyNinth, 0)
    case .bbp:  // (4 + 2 + 1 + 1)·ε/16 ≤ ε
      let parts = [1, 4, 5, 6].map { BBPComponent($0).approximate(within: tolerance / 16).real }
      return (4 * parts[0] - 2 * parts[1] - parts[2] - parts[3], 0)
    }
  }
}
