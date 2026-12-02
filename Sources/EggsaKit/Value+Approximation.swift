//
//  Value+Approximation.swift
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
  /// How close each atom is approximated: about one `Double` ulp at π.
  private static let tolerance = 1e-16

  /// The value as a complex `Double`, rounded at every step.
  ///
  /// Stand-in: no error budget yet. `approximate(within:)` replaces it.
  internal var approximation: (real: Double, imaginary: Double) {
    terms.reduce((real: 0, imaginary: 0)) { sum, entry in
      let (term, coefficient) = entry
      let product = term.atoms.reduce((real: coefficient.approximation, imaginary: 0.0)) {
        partial, factor in
        let atom = factor.key.approximate(within: Self.tolerance)
        return (0..<factor.value).reduce(partial) { running, _ in
          (
            real: running.real * atom.real - running.imaginary * atom.imaginary,
            imaginary: running.real * atom.imaginary + running.imaginary * atom.real
          )
        }
      }
      return (real: sum.real + product.real, imaginary: sum.imaginary + product.imaginary)
    }
  }

  internal var real: Double { approximation.real }
  internal var imaginary: Double { approximation.imaginary }
}
