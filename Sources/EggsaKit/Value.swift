//
//  Value.swift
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

/// A constant value. Stand-in: records the expression it was built from (so
/// the playground shows the fold order), a complex `Double` approximation, and
/// the exact rational when there are no atoms. Replace with the normal form.
internal struct Value: Constant, ExpressibleByIntegerLiteral, CustomStringConvertible {
  internal let description: String
  internal let real: Double
  internal let imaginary: Double
  internal let rational: Rational?

  /// How close each atom is approximated: about one `Double` ulp at π.
  private static let tolerance = 1e-16

  internal static var pi: Value { Pi().value }
  internal static var i: Value { ImaginaryUnit().value }
  internal static var e: Value { Euler().value }

  internal var value: Value { self }

  private init(description: String, real: Double, imaginary: Double, rational: Rational?) {
    self.description = description
    self.real = real
    self.imaginary = imaginary
    self.rational = rational
  }

  internal init(integerLiteral value: Int) { self.init(Rational(value)) }
  internal init(_ value: Int) { self.init(Rational(value)) }
  internal init(_ value: Rational) {
    self.init(
      description: value.denominator == 1
        ? "\(value.numerator)" : "\(value.numerator)/\(value.denominator)",
      real: value.approximation,
      imaginary: 0,
      rational: value
    )
  }

  internal init(atom: AnyAtom) {
    let approximation = atom.approximate(within: Self.tolerance)
    self.init(
      description: atom.description,
      real: approximation.real,
      imaginary: approximation.imaginary,
      rational: nil
    )
  }

  internal static func sqrt(_ radicand: Int) -> Value { SquareRoot(radicand).value }

  internal static func + (lhs: Value, rhs: Value) -> Value {
    Value(
      description: "(\(lhs) + \(rhs))",
      real: lhs.real + rhs.real,
      imaginary: lhs.imaginary + rhs.imaginary,
      rational: lhs.rational.flatMap { left in rhs.rational.map { left + $0 } }
    )
  }

  internal static func * (lhs: Value, rhs: Value) -> Value {
    Value(
      description: "(\(lhs) · \(rhs))",
      real: lhs.real * rhs.real - lhs.imaginary * rhs.imaginary,
      imaginary: lhs.real * rhs.imaginary + lhs.imaginary * rhs.real,
      rational: lhs.rational.flatMap { left in rhs.rational.map { left * $0 } }
    )
  }
}
