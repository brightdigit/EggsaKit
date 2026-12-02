//
//  ValueTests.swift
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

@Suite("Value normal form")
internal struct ValueTests {
  @Test("√8 == 2·√2")
  internal func sqrtPullsOutSquares() {
    #expect(Value.sqrt(8) == 2 * Value.sqrt(2))
    #expect(Value.sqrt(9) == 3)
    #expect(Value.sqrt(-4) == 2 * Value.i)
  }

  @Test("π + 2π == 3π")
  internal func likeTermsCombine() {
    #expect(Value.pi + 2 * Value.pi == 3 * Value.pi)
  }

  @Test("√2 − √2 == 0")
  internal func zeroCoefficientsDrop() {
    #expect(Value.sqrt(2) - Value.sqrt(2) == 0)
  }

  @Test("i · i == −1")
  internal func iSquared() {
    #expect(Value.i * Value.i == -1)
    #expect(Value.i * Value.i * Value.i == -Value.i)
  }

  @Test("√2 · √2 == 2, √2 · √3 == √6")
  internal func rootsCollapse() {
    #expect(Value.sqrt(2) * Value.sqrt(2) == 2)
    #expect(Value.sqrt(2) * Value.sqrt(3) == Value.sqrt(6))
    #expect(Value.sqrt(6) * Value.sqrt(10) == 2 * Value.sqrt(15))
  }

  @Test("1/3 + 1/6 == 1/2")
  internal func rationalsStillReduce() {
    #expect(Value(Rational(1, 3)) + Value(Rational(1, 6)) == Value(Rational(1, 2)))
  }

  @Test("prints in a stable order")
  internal func description() {
    let value = Value(Rational(1, 3)) + 2 * Value.pi - Value.sqrt(8)
    #expect(value.description == "1/3 + 2·π - 2·√2")
    #expect((Value.e * Value.e).description == "e²")
    #expect(Value(0).description == "0")
  }
}
