//
//  ConvergentSeries+Bounds.swift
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
  /// Adds exact terms until the tail bound is under half the requested
  /// width, then widens the sum by the tail.
  internal func bounds(bits: Int) -> ComplexBox {
    let target = Rational(1, 1 << (min(bits, 60) + 1))
    var sum = Interval.zero
    var index = 0
    while true {
      sum = sum + Interval(term(index))
      let tail = tail(after: index)
      if tail <= target {
        let slack = Dyadic(tail, roundingUp: true)
        return ComplexBox(real: sum + Interval(lower: -slack, upper: slack))
      }
      index += 1
    }
  }
}
