//
//  Value+SquareRoot.swift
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
  /// √n with the squares pulled out, so the atom left is squarefree:
  /// √8 is 2·√2, √9 is 3 and √−4 is 2i.
  internal static func sqrt(_ radicand: Int) -> Value {
    guard radicand >= 0 else {
      return i * sqrt(-radicand)
    }
    guard radicand > 1 else {
      return Value(radicand)
    }
    var remaining = radicand
    var outside = 1
    var factor = 2
    while factor * factor <= remaining {
      while remaining.isMultiple(of: factor * factor) {
        remaining /= factor * factor
        outside *= factor
      }
      factor += 1
    }
    guard remaining > 1 else {
      return Value(outside)
    }
    return Value(outside) * Value(atom: AnyAtom(SquareRoot(remaining)))
  }
}
