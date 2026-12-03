//
//  Value+CustomStringConvertible.swift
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

extension Value: CustomStringConvertible {
  /// The rational part first, then terms in a stable order: `1/3 + 2·π + 2·√2`.
  internal var description: String {
    let entries = terms.sorted { left, right in
      if left.key == .one || right.key == .one {
        return left.key == .one
      }
      return left.key.description < right.key.description
    }
    guard !entries.isEmpty else {
      return "0"
    }
    return entries.enumerated()
      .map { index, entry in
        let (term, coefficient) = entry
        let isNegative = coefficient < Rational(0)
        let magnitude = isNegative ? -coefficient : coefficient
        let body =
          if term == .one {
            magnitude.description
          } else if magnitude == Rational(1) {
            term.description
          } else {
            "\(magnitude)·\(term)"
          }
        if index == 0 {
          return isNegative ? "-" + body : body
        }
        return (isNegative ? " - " : " + ") + body
      }
      .joined()
  }
}
