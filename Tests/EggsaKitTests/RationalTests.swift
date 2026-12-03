//
//  RationalTests.swift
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

import Testing

@testable import EggsaKit

@Suite("Rational")
internal struct RationalTests {
  @Test("2/4 reduces to 1/2")
  internal func reduces() {
    #expect(Rational(2, 4) == Rational(1, 2))
    #expect(Rational(1, -2) == Rational(-1, 2))
    #expect(Rational(1, 3) + Rational(1, 6) == Rational(1, 2))
    #expect(Rational(2, 3) * Rational(3, 4) == Rational(1, 2))
    #expect(Rational(1, 2) - Rational(1, 2) == Rational(0))
    #expect(Rational(1, 2) / Rational(1, 4) == Rational(2))
  }

  @Test("comparing large fractions doesn't overflow")
  internal func comparesLargeValues() {
    // Naive cross-multiplication traps: Int.max * 2 overflows.
    let large = Rational(Int.max, 2)
    let same = Rational(Int.max, 2)
    #expect(!(large < same))
    #expect(Rational(Int.max - 1, Int.max) < Rational(Int.max, Int.max - 1))
    #expect(Rational(-1, 3) < Rational(1, 3))
  }

  @Test("Int.min boundary pairs that have representable results")
  internal func intMinBoundaries() {
    // gcd(Int.min, Int.min) is 2^63, which doesn't fit in Int.
    #expect(Rational(0, Int.min) == Rational(0))
    #expect(Rational(Int.min, Int.min) == Rational(1))
    #expect(Rational(Int.min, 2) == Rational(Int.min / 2))
  }
}
