//
//  RoundingCell+Resolve.swift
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

extension RoundingCell {
  /// The value `bounds` provably rounds to: `guess` or a neighbour of it,
  /// whichever cell holds all of `bounds`. `nil` means tighter bounds are
  /// needed.
  internal static func resolve<Number>(
    _ bounds: Interval,
    rule: FloatingPointRoundingRule,
    near guess: Number,
    previous: (Number) -> Number,
    next: (Number) -> Number,
    exactly: (Number) -> Dyadic,
    isEven: (Number) -> Bool
  ) -> Number? {
    [guess, previous(guess), next(guess)].first { candidate in
      RoundingCell(
        previous: exactly(previous(candidate)),
        candidate: exactly(candidate),
        next: exactly(next(candidate)),
        isEven: isEven(candidate),
        rule: rule
      )
      .contains(bounds)
    }
  }
}
