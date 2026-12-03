//
//  Term+Multiplication.swift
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

extension Term {
  private static func power(_ base: Int, _ exponent: Int) -> Int {
    (0..<exponent).reduce(1) { product, _ in product * base }
  }

  /// Reduces iⁿ to ±1 or ±i.
  private static func collapseImaginaryUnit(
    _ atoms: inout [AnyAtom: Int], into coefficient: inout Rational
  ) {
    let imaginaryUnit = AnyAtom(ImaginaryUnit())
    guard let exponent = atoms.removeValue(forKey: imaginaryUnit) else {
      return
    }
    if exponent % 4 >= 2 {
      coefficient = -coefficient
    }
    if !exponent.isMultiple(of: 2) {
      atoms[imaginaryUnit] = 1
    }
  }

  /// Folds every root into one squarefree radicand. Both radicands are
  /// squarefree, so √q·√r = g·√(q/g · r/g) with g = gcd(q, r).
  private static func collapseRoots(_ atoms: inout [AnyAtom: Int], into coefficient: inout Rational)
  {
    var radicand = 1
    for (atom, exponent) in atoms {
      guard let root = atom.base as? SquareRoot else {
        continue
      }
      atoms[atom] = nil
      coefficient *= Rational(power(root.radicand, exponent / 2))
      if !exponent.isMultiple(of: 2) {
        let divisor = Rational.gcd(radicand, root.radicand)
        coefficient *= Rational(divisor)
        radicand = (radicand / divisor) * (root.radicand / divisor)
      }
    }
    if radicand > 1 {
      atoms[AnyAtom(SquareRoot(radicand))] = 1
    }
  }

  /// The product in normal form. Whatever collapses to a rational
  /// (i² = −1, √2·√2 = 2, √2·√6 = 2√3) moves into `coefficient`.
  internal func multiplied(by other: Term) -> (coefficient: Rational, term: Term) {
    var atoms = self.atoms.merging(other.atoms, uniquingKeysWith: +)
    var coefficient = Rational(1)
    Self.collapseImaginaryUnit(&atoms, into: &coefficient)
    Self.collapseRoots(&atoms, into: &coefficient)
    return (coefficient, Term(atoms: atoms))
  }
}
