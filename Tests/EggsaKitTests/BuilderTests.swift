//
//  BuilderTests.swift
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

@Suite("Sum and Product builders")
internal struct BuilderTests {
  @Test("Sum and Product")
  internal func builders() {
    let value = Sum {
      Rational(1, 3)
      Product {
        2
        Pi()
      }
      SquareRoot(8)
    }
    #expect(value == Value(Rational(1, 3)) + 2 * Value.pi + 2 * Value.sqrt(2))
  }

  @Test("buildArray: partial Basel sum")
  internal func baselPartialSum() {
    let value = Sum {
      for index in 1...5 {
        Rational(1, index * index)
      }
    }
    // π²/6 ≈ 1.6449; Int overflows past n ≈ 20.
    #expect(value == Value(Rational(5_269, 3_600)))
  }

  @Test("buildOptional / buildEither")
  internal func conditionals() {
    let includePi = true
    let value = Sum {
      1
      if includePi {
        Pi()
      } else {
        Euler()
      }
    }
    #expect(value == 1 + Value.pi)
  }
}
