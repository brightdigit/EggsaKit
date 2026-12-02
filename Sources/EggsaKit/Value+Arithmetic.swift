//
//  Value+Arithmetic.swift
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
  /// Merges terms and adds coefficients: `π + 2π` is `3π`, `√2 − √2` is 0.
  internal static func + (lhs: Value, rhs: Value) -> Value {
    Value(terms: lhs.terms.merging(rhs.terms, uniquingKeysWith: +))
  }

  internal static prefix func - (operand: Value) -> Value {
    Value(terms: operand.terms.mapValues { -$0 })
  }

  internal static func - (lhs: Value, rhs: Value) -> Value { lhs + -rhs }

  /// Distributes, then collapses each product: `i·i` is −1, `√2·√2` is 2.
  internal static func * (lhs: Value, rhs: Value) -> Value {
    var terms: [Term: Rational] = [:]
    for (leftTerm, leftCoefficient) in lhs.terms {
      for (rightTerm, rightCoefficient) in rhs.terms {
        let product = leftTerm.multiplied(by: rightTerm)
        terms[product.term, default: Rational(0)] +=
          leftCoefficient * rightCoefficient * product.coefficient
      }
    }
    return Value(terms: terms)
  }
}
