//
//  Atom.swift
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

/// An irreducible constant: one factor in a normal-form term, so the normal
/// form can key on it (`[AnyAtom: Int]`).
///
/// Built-in atoms are `Pi`, `Euler`, `ImaginaryUnit`, `SquareRoot` and every
/// `ConvergentSeries`. Two atoms are the same when they're equal values of the
/// same type, so every `Pi()` is one atom and `π + 2π` is `3π`.
internal protocol Atom: Constant, Hashable, Sendable, CustomStringConvertible {
  /// The atom's value within `tolerance`, as real and imaginary parts.
  func approximate(within tolerance: Double) -> (real: Double, imaginary: Double)

  /// A box that contains the atom, each side at most 2⁻ᵇⁱᵗˢ wide when the
  /// atom can manage it. Conversions narrow these until the rounding is
  /// decided. `ConvergentSeries` gets a default; constants with known digits
  /// override it.
  func bounds(bits: Int) -> ComplexBox
}
