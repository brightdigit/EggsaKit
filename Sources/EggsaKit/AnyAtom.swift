//
//  AnyAtom.swift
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

/// A type-erased `Atom`, so a normal-form term can hold any atom and stay
/// `Hashable`.
internal struct AnyAtom: Hashable, Sendable, CustomStringConvertible {
  internal let base: any Atom

  internal var description: String { base.description }

  internal init(_ atom: some Atom) { base = atom }

  internal static func == (lhs: AnyAtom, rhs: AnyAtom) -> Bool { lhs.base.isEqual(to: rhs.base) }

  internal func hash(into hasher: inout Hasher) { base.hashWithType(into: &hasher) }

  internal func approximate(within tolerance: Double) -> (real: Double, imaginary: Double) {
    base.approximate(within: tolerance)
  }
}
