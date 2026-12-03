//
//  ConvergentSeries+Approximation.swift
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

extension ConvergentSeries {
  /// Adds terms until the tail bound drops below `tolerance`.
  ///
  /// Stand-in: sums in `Double` with a hard cap on terms. The real version
  /// sums exact rationals (BigInt-backed) and throws `precisionLimitReached`.
  internal func approximate(within tolerance: Double) -> (real: Double, imaginary: Double) {
    var sum = 0.0
    var index = 0
    while true {
      sum += term(index).approximation
      if tail(after: index).approximation < tolerance {
        return (sum, 0)
      }
      index += 1
      precondition(index < 100_000, "\(self) converges too slowly to reach \(tolerance)")
    }
  }
}
