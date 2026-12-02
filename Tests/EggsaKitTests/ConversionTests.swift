//
//  ConversionTests.swift
//  EggsaKitTests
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

/// Σ (1/2)ᵏ: exactly 2, but as an opaque series nothing knows that.
private struct Halves: ConvergentSeries {
  fileprivate var description: String { "Σ (1/2)ᵏ" }
  fileprivate func term(_ index: Int) -> Rational { Rational(1, 1 << index) }
  fileprivate func tail(after index: Int) -> Rational { Rational(1, 1 << index) }
}

/// Expected values are the true constants rounded once, computed at 60
/// digits in Python's `decimal`.
@Suite("Conversions from bounds")
internal struct ConversionTests {
  @Test("single atoms round to the nearest Double")
  internal func atoms() throws {
    #expect(try Double(Pi()) == .pi)
    #expect(try Double(Euler()) == 2.718281828459045)
    #expect(try Double(SquareRoot(2)) == 2.0.squareRoot())
    #expect(try Double(SquareRoot(3)) == 1.7320508075688772)
  }

  @Test("Float(π) rounds to nearest, unlike Float.pi")
  internal func floatPi() throws {
    #expect(try Float(Pi()) == 3.1415927)
    #expect(Float.pi == 3.1415925)  // the standard library rounds toward zero
    #expect(try Float(Pi(), rounding: .down) == .pi)
  }

  @Test("compound values round once, at the end")
  internal func compound() throws {
    #expect(try Double(Value.pi + Value.sqrt(2)) == 4.555806215962888)
    #expect(try Double(Value.pi * Value.e) == 8.539734222673568)
    #expect(try Double(Value.pi * Value.pi) == 9.869604401089358)
    #expect(try Double(Value.e * Value.e) == 7.38905609893065)
    let mixed = Sum {
      Rational(1, 3)
      Product {
        2
        Pi()
      }
      SquareRoot(8)
    }
    #expect(try Double(mixed) == 9.44494576525911)
  }

  @Test("Int rounds the whole value, not each part")
  internal func integers() throws {
    #expect(try Int(Value.pi + Value(Rational(9, 10)), rounding: .down) == 4)
    #expect(try Int(Pi(), rounding: .up) == 4)
    #expect(try Int(Pi(), rounding: .down) == 3)
    #expect(try Int(-Value.pi, rounding: .towardZero) == -3)
    #expect(try Int(-Value.pi, rounding: .down) == -4)
    #expect(try Int(Value.pi * Value.pi, rounding: .down) == 9)
    #expect(try Int(1_000_000 * Value.sqrt(2)) == 1_414_214)
    #expect(try Int(Rational(5, 2), rounding: .toNearestOrEven) == 2)
  }

  @Test("exact fractions still round exactly")
  internal func fractions() throws {
    #expect(try Double(Rational(1, 3)) == 1.0 / 3.0)
    #expect(try Double(Rational(-2, 7)) == -2.0 / 7.0)
    #expect(try Float(Rational(5, 2), rounding: .toNearestOrEven) == 2.5)
  }

  @Test("errors instead of guesses")
  internal func errors() {
    #expect(throws: ConversionError.notReal) { try Double(ImaginaryUnit()) }
    #expect(throws: ConversionError.notReal) { try Int(Value.sqrt(-4)) }
    // An unrecognized series that is exactly 2 can't be proven to round down to 2.
    #expect(throws: ConversionError.precisionLimitReached) { try Int(Halves(), rounding: .down) }
    // Rounding to nearest has slack on both sides, so it still works.
    #expect((try? Double(Halves())) == 2)
  }
}
