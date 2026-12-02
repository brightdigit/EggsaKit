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
  @Test("reduces to lowest terms on init")
  internal func reducesOnInit() {
    let half = Rational(2, 4)
    #expect(half.numerator == 1)
    #expect(half.denominator == 2)
    #expect(Rational(2, 4) == Rational(1, 2))
  }

  @Test("keeps the denominator positive")
  internal func normalizesSign() {
    #expect(Rational(1, -2) == Rational(-1, 2))
    #expect(Rational(-1, -2) == Rational(1, 2))
    #expect(Rational(1, -2).denominator == 2)
  }

  @Test("zero has one canonical form")
  internal func canonicalZero() {
    #expect(Rational(0, 5) == Rational.zero)
    #expect(Rational(0, -7).denominator == 1)
  }

  @Test("equal values hash equally")
  internal func hashing() {
    let set: Set<Rational> = [Rational(1, 2), Rational(2, 4), Rational(-3, -6)]
    #expect(set.count == 1)
  }

  @Test("integer literals")
  internal func integerLiteral() {
    let three: Rational = 3
    #expect(three == Rational(3, 1))
    #expect(three.isInteger)
  }

  @Test(
    "arithmetic",
    arguments: [
      (Rational(1, 3) + Rational(1, 6), Rational(1, 2)),
      (Rational(1, 2) - Rational(1, 3), Rational(1, 6)),
      (Rational(2, 3) * Rational(3, 4), Rational(1, 2)),
      (Rational(1, 2) / Rational(1, 4), Rational(2)),
      (-Rational(1, 2), Rational(-1, 2)),
      (Rational(1, 2) - Rational(1, 2), Rational.zero),
    ]
  )
  internal func arithmetic(result: Rational, expected: Rational) {
    #expect(result == expected)
  }

  @Test("compound assignment")
  internal func compoundAssignment() {
    var sum: Rational = 0
    for index in 1...4 { sum += Rational(1, index * (index + 1)) }  // telescopes to 1 - 1/5
    #expect(sum == Rational(4, 5))
  }

  @Test("ordering")
  internal func ordering() {
    #expect(Rational(1, 3) < Rational(1, 2))
    #expect(Rational(-1, 2) < Rational(1, 3))
    #expect(
      [Rational(1, 2), Rational(-1), Rational(1, 3)].sorted() == [
        -1, Rational(1, 3), Rational(1, 2),
      ])
  }

  @Test("cross-reduces before multiplying, so large values don't overflow")
  internal func crossReduction() {
    #expect(Rational(Int.max, 2) * Rational(2, Int.max) == 1)
    #expect(Rational(1, Int.max) + Rational(1, Int.max) == Rational(2, Int.max))
  }

  @Test("reciprocal")
  internal func reciprocal() {
    #expect(Rational(-2, 3).reciprocal == Rational(-3, 2))
  }

  @Test("description")
  internal func description() {
    #expect(Rational(3).description == "3")
    #expect(Rational(-2, 4).description == "-1/2")
  }
}
