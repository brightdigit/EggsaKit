//
//  Pi+Bounds.swift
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

extension Pi {
  /// π to 18 places: 3.141592653589793238 < π < 3.141592653589793239.
  ///
  /// `Double.pi` alone can't settle how π rounds to a `Double`: π lies
  /// between it and `Double.pi.nextUp`, a gap that straddles the rounding
  /// midpoint. These bounds are about 2⁻⁶⁰ wide, so no series is needed.
  internal func bounds(bits _: Int) -> ComplexBox {
    let scale = 1_000_000_000_000_000_000
    return ComplexBox(
      real: Interval(
        lower: Dyadic(Rational(3_141_592_653_589_793_238, scale), roundingUp: false),
        upper: Dyadic(Rational(3_141_592_653_589_793_239, scale), roundingUp: true)
      )
    )
  }
}
