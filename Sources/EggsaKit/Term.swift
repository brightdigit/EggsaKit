//
//  Term.swift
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

/// A product of atoms with positive exponents: π²·√2 is `[π: 2, √2: 1]`.
/// The empty term is 1.
///
/// In normal form a term holds `i` at most once and at most one square root,
/// with a squarefree radicand; `multiplied(by:)` keeps it that way.
internal struct Term: Hashable, Sendable {
  /// The term with no atoms, which multiplies a rational coefficient by 1.
  internal static let one = Term(atoms: [:])

  internal let atoms: [AnyAtom: Int]

  internal init(atoms: [AnyAtom: Int]) {
    self.atoms = atoms.filter { $0.value != 0 }
  }

  internal init(_ atom: AnyAtom) { self.init(atoms: [atom: 1]) }
}
