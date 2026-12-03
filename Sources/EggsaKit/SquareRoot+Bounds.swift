//
//  SquareRoot+Bounds.swift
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

extension SquareRoot {
  /// Starts from `Double`'s square root, which IEEE 754 rounds correctly so
  /// √n is within one ulp either way, then bisects past `Double` precision.
  internal func bounds(bits: Int) -> ComplexBox {
    let magnitude = radicand.magnitude
    precondition(magnitude < 1 << 53, "√\(radicand) is past exact Double range")
    let root = Double(magnitude).squareRoot()
    let interval: Interval
    if let whole = UInt(exactly: root), whole * whole == magnitude {
      interval = Interval(exactly: Dyadic(Int(whole)))
    } else {
      let square = Dyadic(Int(magnitude))
      let target = Dyadic(Rational(1, 1 << min(bits, 61)), roundingUp: false)
      var lower = Dyadic(exactly: root.nextDown)
      var upper = Dyadic(exactly: root.nextUp)
      var steps = 0
      while steps < 64, Dyadic.adding(upper, -lower, roundingUp: true) > target {
        let middle = Dyadic.adding(lower, upper, roundingUp: false).halved
        if Dyadic.multiplying(middle, middle, roundingUp: true) < square {
          lower = middle
        } else if Dyadic.multiplying(middle, middle, roundingUp: false) > square {
          upper = middle
        } else {
          break
        }
        steps += 1
      }
      interval = Interval(lower: lower, upper: upper)
    }
    return radicand < 0 ? ComplexBox(real: .zero, imaginary: interval) : ComplexBox(real: interval)
  }
}
